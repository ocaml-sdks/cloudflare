module Rt = Cloudflare_runtime
module Api = Cloudflare_api_queues.Messages

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type t = { base_url : string option; auth : Rt.auth; account_id : string; queue_id : string; client : R.client }

  let v ?base_url ~auth ~account_id ~queue_id client = { base_url; auth; account_id; queue_id; client }
  let run t op = run ?base_url:t.base_url ~auth:t.auth t.client op

  let message ?delay_seconds (p : Cloudflare_queues.payload) : Api.Queue_message.t =
    {
      delay_seconds = Option.map float delay_seconds;
      content_type =
        (match p with
        | `Text s -> Text { Api.Queue_message_text.body = Some s }
        | `Json j -> Json { Api.Queue_message_json.body = Some j });
    }

  let send ?delay_seconds t p =
    Io.map ignore (run t (Api.push ~queue_id:t.queue_id ~account_id:t.account_id ~body:(message ?delay_seconds p) ()))

  let send_batch ?delay_seconds t ps =
    let body : Api.Queue_batch.t =
      { delay_seconds = Option.map float delay_seconds; messages = Some (List.map (fun p -> message p) ps) }
    in
    Io.map ignore (run t (Api.bulk_push ~queue_id:t.queue_id ~account_id:t.account_id ~body ()))

  type lease = string

  (* Pulled bodies are strings; the content type, when known, is in the
     metadata ("CF-Content-Type"). JSON bodies are decoded. *)
  let content_type (m : Jsont.json option) =
    match m with
    | Some (Jsont.Object (mems, _)) -> (
        match List.find_opt (fun ((n, _), _) -> String.lowercase_ascii n = "cf-content-type") mems with
        | Some (_, Jsont.String (s, _)) -> Some s
        | _ -> None)
    | _ -> None

  let body_of (item : Api.Queue_pull_batch_item.t) : Cloudflare_queues.body =
    let s = Option.value ~default:"" item.body in
    match content_type item.metadata with
    | Some "json" -> (
        match Jsont_bytesrw.decode_string Jsont.json s with Ok j -> `Json j | Error _ -> `Text s)
    | _ -> `Text s

  let pull ?(batch_size = 5) ?(visibility_timeout_ms = 30000) t =
    let body : Api.Pull_body.t =
      { batch_size = Some (float batch_size); visibility_timeout_ms = Some (float visibility_timeout_ms) }
    in
    Io.map
      (fun (r : Api.Pull_result.t) ->
        List.map
          (fun (item : Api.Queue_pull_batch_item.t) ->
            ( {
                Cloudflare_queues.id = Option.value ~default:"" item.id;
                timestamp_ms = Option.value ~default:0. item.timestamp_ms;
                (* The REST API counts previous attempts (0 on the first
                   delivery); Workers count deliveries, from 1. *)
                attempts = 1 + Option.fold ~none:0 ~some:Float.to_int item.attempts;
                body = body_of item;
              },
              Option.value ~default:"" item.lease_id ))
          (Option.value ~default:[] r.messages))
      (run t (Api.pull ~queue_id:t.queue_id ~account_id:t.account_id ~body ()))

  let ack ?(retry = []) t leases =
    let body : Api.Ack_body.t =
      {
        acks = Some (List.map (fun l -> { Api.Ack_body_acks_item.lease_id = Some l }) leases);
        retries =
          Some
            (List.map
               (fun (l, d) -> { Api.Ack_body_retries_item.lease_id = Some l; delay_seconds = Option.map float d })
               retry);
      }
    in
    Io.map ignore (run t (Api.ack ~queue_id:t.queue_id ~account_id:t.account_id ~body ()))
end
