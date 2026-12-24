(* native_eio: the D1 scenario through the REST API, with Eio
   (Cloudflare_d1_eio). Arguments and token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_d1_eio)

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let client =
    Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env)
      ~clock:(Eio.Stdenv.clock env) ()
  in
  print_string
    (Rest_check.run
       (Cloudflare_d1_eio.v ~account_id:Sys.argv.(1) ~database_id:Sys.argv.(2)
          (Cloudflare_eio.Client.make
             (Cloudflare_runtime.Token (token ()))
             client)))
