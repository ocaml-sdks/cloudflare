(* native_async ACCOUNT_ID: the Workers AI scenario through the REST API,
   with Async (billed). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_services_async.Ai)

let token () =
  let file = Option.value ~default:(Filename.concat (Sys.getenv "HOME") ".config/cloudflare/ai-token") (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE") in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let ai = Cloudflare_services_async.Ai.v ~auth:(Cloudflare_runtime.Token (token ())) ~account_id:Sys.argv.(1) () in
  print_string (Async_unix.Thread_safe.block_on_async_exn (fun () -> Rest_check.run ai))
