module Rt = Cloudflare_runtime
module Keys = Cloudflare_api_kv.Keys
module Metadata = Cloudflare_api_kv.Metadata

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type t = { base_url : string option; auth : Rt.auth; account_id : string; namespace_id : string; client : R.client }

  let v ?base_url ~auth ~account_id ~namespace_id client = { base_url; auth; account_id; namespace_id; client }
  let run t op = run ?base_url:t.base_url ~auth:t.auth t.client op

  (* A missing key is a 404. *)
  let run_opt t op = run_opt ?base_url:t.base_url ~auth:t.auth t.client op

  let get t key = run_opt t (Keys.get ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ())

  let get_with_metadata t key =
    let* value = get t key in
    match value with
    | None -> Io.return None
    | Some value ->
        Io.map
          (fun m ->
            let m = match m with Some (Jsont.Null _) -> None | m -> m in
            Some (value, m))
          (run_opt t (Metadata.get ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ()))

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
          { op with body = Some (Rt.Raw_body { content_type; data }) }
    in
    Io.map ignore (run t op)

  let delete t key =
    Io.map ignore (run t (Keys.delete ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id ()))

  let list ?prefix ?limit ?cursor t =
    let* () = guard (fun () -> Cloudflare_kv.check_limit limit) in
    Io.map
      (fun (p : Keys.Key.t Rt.page) ->
        {
          Cloudflare_kv.keys =
            List.map
              (fun (k : Keys.Key.t) -> { Cloudflare_kv.name = k.name; expiration = k.expiration; metadata = k.metadata })
              p.items;
          cursor = (match p.info with Some { cursor = Some c; _ } when c <> "" -> Some c | _ -> None);
        })
      (run t
         (Keys.list ~namespace_id:t.namespace_id ~account_id:t.account_id ?prefix ?cursor
            ?limit:(Option.map float limit) ()))
end
