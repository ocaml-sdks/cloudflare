(* native ACCOUNT_ID QUEUE_ID: produce through the REST API, then consume as
   an HTTP pull consumer (the queue needs one). Retries one message once.
   Token from $CLOUDFLARE_API_TOKEN_FILE (needs "Queues: Edit"). *)

let ( let* ) = Lwt.bind
let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)

let describe : Cloudflare_queues.body -> string = function
  | `Text s -> Printf.sprintf "text %S" s
  | `Json j -> "json " ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)
  | `Bytes _ -> "bytes"

let main q =
  let* () = Queue_rest.send q (`Text "hello") in
  let* () = Queue_rest.send q (`Json (json {|{"n":1,"s":"hé"}|})) in
  let* () = Queue_rest.send_batch q [ `Json (json {|{"batch":1}|}); `Json (json {|{"batch":2}|}) ] in
  let* () = Queue_rest.send q (`Text "retry-me") in
  print_endline "sent 5 messages";
  (* Pull until everything (and the retry) has been seen, for up to ~60 s. *)
  let rec loop seen retried tries =
    if (List.length seen >= 6 && retried) || tries = 0 then Lwt.return seen
    else
      let* batch = Queue_rest.pull ~batch_size:10 ~visibility_timeout_ms:10000 q in
      let to_retry, to_ack =
        List.partition (fun ((m : Cloudflare_queues.message), _) -> m.body = `Text "retry-me" && m.attempts = 1) batch
      in
      let* () = if batch = [] then Lwt.return () else Queue_rest.ack ~retry:(List.map (fun (_, l) -> (l, None)) to_retry) q (List.map snd to_ack) in
      let seen = seen @ List.map (fun ((m : Cloudflare_queues.message), _) -> Printf.sprintf "attempt %d, %s" m.attempts (describe m.body)) batch in
      let* () = if batch = [] then Lwt_unix.sleep 2. else Lwt.return () in
      loop seen (retried || to_retry <> []) (tries - 1)
  in
  let* seen = loop [] false 30 in
  List.iter (fun s -> print_endline ("  " ^ s)) (List.sort compare seen);
  Lwt.return ()

let () =
  let file = Option.value ~default:(Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token") (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE") in
  let token = String.trim (In_channel.with_open_bin file In_channel.input_all) in
  let q = Queue_rest.v ~auth:(Cloudflare_runtime.Token token) ~account_id:Sys.argv.(1) ~queue_id:Sys.argv.(2) () in
  try Lwt_main.run (main q) with Cloudflare_lwt.Error e -> Format.printf "ERROR: %a@." Cloudflare_runtime.pp_error e
