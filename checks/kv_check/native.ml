(* native ACCOUNT_ID NAMESPACE_ID: the KV scenario through the REST API.
   Token from $CLOUDFLARE_API_TOKEN_FILE or ~/.config/cloudflare/api-token
   (needs "Workers KV Storage: Edit"). Only touches keys under ocaml-cloudflare-test/. *)

module Rest_check = Check.Make (Cloudflare_services_lwt.Kv)

let token () =
  let file =
    match Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE" with
    | Some f -> f
    | None -> Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token"
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let account_id = Sys.argv.(1) and namespace_id = Sys.argv.(2) in
  let kv = Cloudflare_services_lwt.Kv.v ~account_id ~namespace_id (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token (token ()))) in
  print_string (Lwt_main.run (Rest_check.run kv))
