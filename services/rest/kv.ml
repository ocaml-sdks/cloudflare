module Rt = Cloudflare_runtime
module Keys = Cloudflare_api_kv.Keys
module Metadata = Cloudflare_api_kv.Metadata

module type S = Kv_intf.S

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type client = R.client
  type t = { account_id : string; namespace_id : string; client : R.client }

  let v ~account_id ~namespace_id client = { account_id; namespace_id; client }
  let client t = t.client
  let account_id t = t.account_id
  let namespace_id t = t.namespace_id
  let run t op = run t.client op

  (* A missing key is a 404. *)
  let run_opt t op = run_opt t.client op

  let get_op t key =
    Keys.get ~key_name:key ~namespace_id:t.namespace_id ~account_id:t.account_id
      ()

  let metadata_op t key =
    Metadata.get ~key_name:key ~namespace_id:t.namespace_id
      ~account_id:t.account_id ()

  let get t key = run_opt t (get_op t key)

  let get_with_metadata t key =
    let* value = get t key in
    match value with
    | None -> Io.return None
    | Some value ->
        Io.map
          (fun m ->
            let m = match m with Some (Jsont.Null _) -> None | m -> m in
            Some (value, m))
          (run_opt t (metadata_op t key))

  (* With metadata, the value is sent as multipart/form-data. *)
  let put_op ?expiration ?expiration_ttl ?metadata t key value =
    let expiration = Option.map Float.floor expiration in
    let op =
      Keys.put ~key_name:key ~namespace_id:t.namespace_id
        ~account_id:t.account_id ?expiration
        ?expiration_ttl:(Option.map float expiration_ttl)
        ~body:value ()
    in
    match metadata with
    | None -> op
    | Some m ->
        {
          op with
          body =
            Some
              (Rt.Multipart_body
                 [
                   Rt.Multipart.text "value" value;
                   Rt.Multipart.text "metadata" (Cloudflare_kv.json_to_string m);
                 ]);
        }

  let put ?expiration ?expiration_ttl ?metadata t key value =
    let* op =
      guard (fun () -> put_op ?expiration ?expiration_ttl ?metadata t key value)
    in
    Io.map ignore (run t op)

  let delete_op t key =
    Keys.delete ~key_name:key ~namespace_id:t.namespace_id
      ~account_id:t.account_id ()

  let delete t key = run t (delete_op t key)

  let list_op ?prefix ?limit ?cursor t =
    Keys.list ~namespace_id:t.namespace_id ~account_id:t.account_id ?prefix
      ?cursor ?limit:(Option.map float limit) ()

  let list ?prefix ?limit ?cursor t =
    let* () = guard (fun () -> Cloudflare_kv.check_limit limit) in
    Io.map
      (fun (p : Keys.Key.t Rt.page) ->
        {
          Cloudflare_kv.keys =
            List.map
              (fun (k : Keys.Key.t) ->
                {
                  Cloudflare_kv.name = k.name;
                  expiration = k.expiration;
                  metadata = k.metadata;
                })
              p.items;
          cursor =
            (match p.info with
            | Some { cursor = Some c; _ } when c <> "" -> Some c
            | _ -> None);
        })
      (run t (list_op ?prefix ?limit ?cursor t))

  module Ext = Cloudflare_kv.Make (struct
    module Io = Io

    type nonrec t = t

    let get = get
    let get_with_metadata = get_with_metadata
    let put = put
    let delete = delete
    let list = list
  end)

  let get_json = Ext.get_json
  let put_json = Ext.put_json
  let fold_keys = Ext.fold_keys
end
