(* native ACCOUNT_ID BUCKET: the R2 scenario through the REST API.
   Token from $CLOUDFLARE_API_TOKEN_FILE (needs "Workers R2 Storage: Edit"). *)
module Rest_check = Check.Make (Cloudflare_r2_lwt)

let () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  let token =
    String.trim (In_channel.with_open_bin file In_channel.input_all)
  in
  let bucket =
    Cloudflare_r2_lwt.v ~account_id:Sys.argv.(1) ~bucket:Sys.argv.(2)
      (Cloudflare_lwt.Client.make (Cloudflare_runtime.Token token))
  in
  print_string (Lwt_main.run (Rest_check.run bucket))
