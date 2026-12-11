(* native_async ACCOUNT_ID: the Workers AI scenario through the REST API,
   with Async (billed). Token as for native.ml. *)

module Rest_check = Check.Make (Cloudflare_ai_async)

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/ai-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let ai =
    Cloudflare_ai_async.v ~account_id:Sys.argv.(1)
      (Cloudflare_async.Client.make (Cloudflare_runtime.Token (token ())))
  in
  print_string
    (Async_unix.Thread_safe.block_on_async_exn (fun () -> Rest_check.run ai));
  let pieces =
    Async_unix.Thread_safe.block_on_async_exn (fun () ->
        Async_kernel.Deferred.bind
          (Cloudflare_ai_async.stream_text ai
             "@cf/ibm-granite/granite-4.0-h-micro"
             (Cloudflare_ai.Text_generation.input ~max_tokens:24 ~seed:1
                [ { role = "user"; content = "Count from 1 to 5." } ]))
          ~f:Async_kernel.Pipe.to_list)
  in
  Printf.printf "stream_text: %d pieces: %S\n" (List.length pieces)
    (String.concat "" pieces)
