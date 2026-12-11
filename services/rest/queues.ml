module Rt = Cloudflare_runtime
module Api = Cloudflare_api_queues.Messages

module type S = Queues_intf.S

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type client = R.client
  type t = { account_id : string; queue_id : string; client : R.client }

  let v ~account_id ~queue_id client = { account_id; queue_id; client }
  let client t = t.client
  let account_id t = t.account_id
  let queue_id t = t.queue_id
  let run t op = run t.client op

  let message ?delay_seconds (p : Cloudflare_queues.payload) :
      Api.Queue_message.t =
    {
      delay_seconds = Option.map float delay_seconds;
      content_type =
        (match p with
        | `Text s -> Text { Api.Queue_message_text.body = Some s }
        | `Json j -> Json { Api.Queue_message_json.body = Some j });
    }

  let send_op ?delay_seconds t p =
    Api.push ~queue_id:t.queue_id ~account_id:t.account_id
      ~body:(message ?delay_seconds p) ()

  let send ?delay_seconds t p =
    Io.map ignore (run t (send_op ?delay_seconds t p))

  let send_batch_op ?delay_seconds t ps =
    let body : Api.Queue_batch.t =
      {
        delay_seconds = Option.map float delay_seconds;
        messages = Some (List.map (fun p -> message p) ps);
      }
    in
    Api.bulk_push ~queue_id:t.queue_id ~account_id:t.account_id ~body ()

  let send_batch ?delay_seconds t = function
    | [] -> Io.return ()
    | ps -> Io.map ignore (run t (send_batch_op ?delay_seconds t ps))

  type lease = string

  (* Pulled bodies are strings; the content type, when known, is in the
     metadata ("CF-Content-Type"). Cloudflare documents json and bytes
     bodies as base64-encoded, but json bodies sent over REST came back as
     plain JSON (checks/queue_check, 2026-11-28): a json body is parsed as
     it is, or else decoded from base64 then parsed, and a bytes body is
     decoded from base64 when it is valid base64. *)
  let content_type (m : Jsont.json option) =
    match m with
    | Some (Jsont.Object (mems, _)) -> (
        match
          List.find_opt
            (fun ((n, _), _) -> String.lowercase_ascii n = "cf-content-type")
            mems
        with
        | Some (_, Jsont.String (s, _)) ->
            Some (String.lowercase_ascii (String.trim s))
        | _ -> None)
    | _ -> None

  let of_base64 s =
    Result.to_option (Jsont.Json.decode Rt.base64 (Jsont.Json.string s))

  let parse s = Result.to_option (Jsont_bytesrw.decode_string Jsont.json s)

  let body_of (item : Api.Queue_pull_batch_item.t) : Cloudflare_queues.body =
    let s = Option.value ~default:"" item.body in
    match content_type item.metadata with
    | Some "json" -> (
        match parse s with
        | Some j -> `Json j
        | None -> (
            match Option.bind (of_base64 s) parse with
            | Some j -> `Json j
            | None -> `Text s))
    | Some "bytes" -> `Bytes (Option.value ~default:s (of_base64 s))
    | _ -> `Text s

  let pull_op ?(batch_size = 5) ?(visibility_timeout_ms = 30000) t =
    let body : Api.Pull_body.t =
      {
        batch_size = Some (float batch_size);
        visibility_timeout_ms = Some (float visibility_timeout_ms);
      }
    in
    Api.pull ~queue_id:t.queue_id ~account_id:t.account_id ~body ()

  let pull ?batch_size ?visibility_timeout_ms t =
    Io.map
      (fun (r : Api.Pull_result.t) ->
        List.map
          (fun (item : Api.Queue_pull_batch_item.t) ->
            ( {
                Cloudflare_queues.id = Option.value ~default:"" item.id;
                timestamp_ms = Option.value ~default:0. item.timestamp_ms;
                (* The REST API counts previous attempts (0 on the first
                   delivery); Workers count deliveries, from 1. *)
                attempts =
                  1 + Option.fold ~none:0 ~some:Float.to_int item.attempts;
                body = body_of item;
              },
              Option.value ~default:"" item.lease_id ))
          (Option.value ~default:[] r.messages))
      (run t (pull_op ?batch_size ?visibility_timeout_ms t))

  let ack_op ?(retry = []) t leases =
    let body : Api.Ack_body.t =
      {
        acks =
          Some
            (List.map
               (fun l -> { Api.Ack_body_acks_item.lease_id = Some l })
               leases);
        retries =
          Some
            (List.map
               (fun (l, d) ->
                 {
                   Api.Ack_body_retries_item.lease_id = Some l;
                   delay_seconds = Option.map float d;
                 })
               retry);
      }
    in
    Api.ack ~queue_id:t.queue_id ~account_id:t.account_id ~body ()

  let ack ?retry t leases =
    let* (r : Api.Ack_result.t) = run t (ack_op ?retry t leases) in
    match r.warnings with
    | Some w when not (Rt.String_map.is_empty w) ->
        let details =
          String.concat "; "
            (List.map (fun (k, v) -> k ^ ": " ^ v) (Rt.String_map.bindings w))
        in
        Io.fail (Rt.Error (Rt.Runtime ("Queues.ack warnings: " ^ details)))
    | _ -> Io.return ()

  module Ext = Cloudflare_queues.Make_producer (struct
    module Io = Io

    type nonrec t = t

    let send = send
    let send_batch = send_batch
  end)

  let send_json = Ext.send_json
  let send_batch_json = Ext.send_batch_json
end
