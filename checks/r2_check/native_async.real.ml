(* native_async: the R2 scenario through the REST API, with Async
   (Cloudflare_r2_async). Arguments and token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_r2_async)

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let x =
    Cloudflare_r2_async.v ~account_id:Sys.argv.(1) ~bucket:Sys.argv.(2)
      (Cloudflare_async.Client.make (Cloudflare_runtime.Token (token ())))
  in
  print_string
    (Async_unix.Thread_safe.block_on_async_exn (fun () -> Rest_check.run x))
