(* native_eio ACCOUNT_ID NAMESPACE_ID: the KV scenario through the REST API,
   with Eio (Cloudflare_kv_eio). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_kv_eio)

let token () =
  let file =
    match Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE" with
    | Some f -> f
    | None -> Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token"
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let account_id = Sys.argv.(1) and namespace_id = Sys.argv.(2) in
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let client =
    Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env)
      ~clock:(Eio.Stdenv.clock env) ()
  in
  let kv =
    Cloudflare_kv_eio.v ~account_id ~namespace_id
      (Cloudflare_eio.Client.make (Cloudflare_runtime.Token (token ())) client)
  in
  print_string (Rest_check.run kv)
