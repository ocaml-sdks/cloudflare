(* native_eio: the D1 scenario through the REST API, with Eio
   (Cloudflare_services_eio.D1). Arguments and token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_services_eio.D1)

let token () =
  let file = Option.value ~default:(Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token") (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE") in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  Eio_main.run @@ fun env ->
  let client = Cloudflare_eio.make ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
  print_string (Rest_check.run (Cloudflare_services_eio.D1.v ~account_id:Sys.argv.(1) ~database_id:Sys.argv.(2) (Cloudflare_eio.Client.make (Cloudflare_runtime.Token (token ())) client)))
