(* A Worker that produces to and consumes from the same queue.
   /send      text, JSON, bytes, a batch of 2, and "retry-me"
   /received  what the consumer recorded (in KV)
   The consumer retries "retry-me" on its first attempt. *)

open Cloudflare_worker

let ( let* ) = Lwt.bind
let prefix = "ocaml-cloudflare-test/q/"
let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)

let describe : Cloudflare_queues.body -> string = function
  | `Text s -> Printf.sprintf "text %S" s
  | `Json j ->
      "json " ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)
  | `Bytes b ->
      Printf.sprintf "bytes [%s]"
        (String.concat ","
           (List.map
              (fun c -> string_of_int (Char.code c))
              (List.of_seq (String.to_seq b))))

let fetch req env _ctx =
  let q = Env.queue env and kv = Env.kv env in
  match Request.path req with
  | "/send" ->
      let* () = Cloudflare_worker.Queues.send q (`Text "hello") in
      let* () =
        Cloudflare_worker.Queues.send q (`Json (json {|{"n":1,"s":"hé"}|}))
      in
      let* () = Cloudflare_worker.Queues.send_bytes q "\000\001\255" in
      let* () =
        Cloudflare_worker.Queues.send_batch q
          [ `Json (json {|{"batch":1}|}); `Json (json {|{"batch":2}|}) ]
      in
      let* () = Cloudflare_worker.Queues.send q (`Text "retry-me") in
      Lwt.return (Response.text "sent 6 messages\n")
  | "/received" ->
      let* page = Cloudflare_worker.Kv.list ~prefix kv in
      let* lines =
        Lwt_list.map_s
          (fun (k : Cloudflare_kv.key) ->
            Lwt.map
              (fun v -> Option.value ~default:"?" v)
              (Cloudflare_worker.Kv.get kv k.name))
          page.keys
      in
      Lwt.return
        (Response.text (String.concat "\n" (List.sort compare lines) ^ "\n"))
  | _ -> Lwt.return (Response.text ~status:404 "not found\n")

let queue batch env _ctx =
  let kv = Env.kv env in
  Lwt_list.iter_s
    (fun m ->
      let msg = Queue_batch.message m in
      let line =
        Printf.sprintf "%s: attempt %d, %s" (Queue_batch.queue batch)
          msg.attempts (describe msg.body)
      in
      let* () =
        Cloudflare_worker.Kv.put kv
          (prefix ^ msg.id ^ "/" ^ string_of_int msg.attempts)
          line
      in
      (match msg.body with
      | `Text "retry-me" when msg.attempts = 1 -> Queue_batch.retry m
      | _ -> Queue_batch.ack m);
      Lwt.return ())
    (Queue_batch.messages batch)

let () = run ~fetch ~queue ()
