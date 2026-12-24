(* native_eio ACCOUNT_ID: the Workers AI scenario through the REST API, with
   Eio (billed). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_ai_eio)

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/ai-token")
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
  let ai =
    Cloudflare_ai_eio.v ~account_id:Sys.argv.(1)
      (Cloudflare_eio.Client.make (Cloudflare_runtime.Token (token ())) client)
  in
  print_string (Rest_check.run ai);
  let pieces = ref [] in
  Cloudflare_ai_eio.stream_text ai "@cf/ibm-granite/granite-4.0-h-micro"
    (Cloudflare_ai.Text_generation.input ~max_tokens:24 ~seed:1
       [ { role = "user"; content = "Count from 1 to 5." } ])
    (fun p -> pieces := p :: !pieces);
  Printf.printf "stream_text: %d pieces: %S\n" (List.length !pieces)
    (String.concat "" (List.rev !pieces))
