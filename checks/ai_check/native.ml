(* native ACCOUNT_ID: the Workers AI scenario through the REST API (billed).
   Token from $CLOUDFLARE_API_TOKEN_FILE (needs "Workers AI: Read"). *)
module Rest_check = Check.Make (Cloudflare_ai_lwt)

let () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/ai-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  let token =
    String.trim (In_channel.with_open_bin file In_channel.input_all)
  in
  let ai =
    Cloudflare_ai_lwt.v ~account_id:Sys.argv.(1)
      (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token token))
  in
  print_string (Lwt_main.run (Rest_check.run ai));
  print_string
    (Lwt_main.run
       (Extras.run ~stream_text:Cloudflare_ai_lwt.stream_text
          ~run_bytes:Cloudflare_ai_lwt.run_bytes ai))
