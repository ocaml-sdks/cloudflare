(* native_eio ACCOUNT_ID: the Workers AI scenario through the REST API, with
   Eio (billed). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_services_eio.Ai)

let token () =
  let file = Option.value ~default:(Filename.concat (Sys.getenv "HOME") ".config/cloudflare/ai-token") (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE") in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  Eio_main.run @@ fun env ->
  let client = Cloudflare_eio.make ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
  print_string (Rest_check.run (Cloudflare_services_eio.Ai.v ~auth:(Cloudflare_runtime.Token (token ())) ~account_id:Sys.argv.(1) client))
