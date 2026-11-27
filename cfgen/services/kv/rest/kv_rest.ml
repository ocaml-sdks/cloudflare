module R = Cloudflare_runtime
module Keys = Cloudflare_kv_rest_api.Kv_keys
module Metadata = Cloudflare_kv_rest_api.Kv_metadata

type t = { base_url : string option; auth : R.auth; account_id : string; namespace_id : string }

let v ?base_url ~auth ~account_id ~namespace_id () = { base_url; auth; account_id; namespace_id }
let run t op = Cloudflare_lwt.run ?base_url:t.base_url ~auth:t.auth op

(* A missing key is a 404. *)
let or_none f =
  Lwt.catch
    (fun () -> Lwt.map Option.some (f ()))
    (function Cloudflare_lwt.Error (R.Api { status = 404; _ }) -> Lwt.return None | e -> Lwt.fail e)

let get t key =
  or_none (fun () -> run t (Keys.get ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ()))

let get_with_metadata t key =
  Lwt.bind (get t key) (function
    | None -> Lwt.return None
    | Some value ->
        Lwt.map
          (fun m ->
            let m = match m with Some (Jsont.Null _) -> None | m -> m in
            Some (value, m))
          (or_none (fun () ->
               run t (Metadata.get ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ()))))

(* With metadata, the value is sent as multipart/form-data. *)
let multipart ~value ~metadata =
  let boundary = "cfgen-" ^ Digest.to_hex (Digest.string (value ^ metadata)) in
  let part name content =
    Printf.sprintf "--%s\r\nContent-Disposition: form-data; name=%S\r\n\r\n%s\r\n" boundary name content
  in
  ( "multipart/form-data; boundary=" ^ boundary,
    part "value" value ^ part "metadata" metadata ^ "--" ^ boundary ^ "--\r\n" )

let put ?expiration ?expiration_ttl ?metadata t key value =
  let op =
    Keys.put ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ?expiration
      ?expiration_ttl:(Option.map float expiration_ttl) ~body:value ()
  in
  let op =
    match metadata with
    | None -> op
    | Some m ->
        let content_type, data = multipart ~value ~metadata:(Cloudflare_kv.json_to_string m) in
        { op with body = Some (R.Raw_body { content_type; data }) }
  in
  Lwt.map ignore (run t op)

let delete t key =
  Lwt.map ignore (run t (Keys.delete ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ()))

let list ?prefix ?limit ?cursor t =
  Lwt.bind (Cloudflare_kv.check_limit limit) @@ fun () ->
  Lwt.map
    (fun (p : Keys.Key.t R.page) ->
      {
        Cloudflare_kv.keys =
          List.map
            (fun (k : Keys.Key.t) -> { Cloudflare_kv.name = k.name; expiration = k.expiration; metadata = k.metadata })
            p.items;
        cursor =
          (match p.info with Some { cursor = Some c; _ } when c <> "" -> Some c | _ -> None);
      })
    (run t
       (Keys.list ~namespace_id:t.namespace_id ~account_id:t.account_id ?prefix ?cursor
          ?limit:(Option.map float limit) ()))
