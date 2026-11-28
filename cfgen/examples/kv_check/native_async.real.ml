(* native_async ACCOUNT_ID NAMESPACE_ID: the KV scenario through the REST
   API, with Async (Cloudflare_services_async.Kv). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_services_async.Kv)

let token () =
  let file =
    match Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE" with
    | Some f -> f
    | None -> Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token"
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let account_id = Sys.argv.(1) and namespace_id = Sys.argv.(2) in
  let kv = Cloudflare_services_async.Kv.v ~account_id ~namespace_id (Cloudflare_async.Client.make (Cloudflare_runtime.Token (token ()))) in
  print_string (Async_unix.Thread_safe.block_on_async_exn (fun () -> Rest_check.run kv))
