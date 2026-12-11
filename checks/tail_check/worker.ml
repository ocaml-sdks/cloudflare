(* A tail Worker: records what it receives from the Worker it tails
   (producer/), in KV; GET /last shows it. *)
module W = Cloudflare_worker
module T = Cloudflare_worker_bindings.Trace_item

let describe (item : T.t) =
  Printf.sprintf "script %s, outcome %s, event %s, logs [%s], exceptions [%s]"
    (Option.value (T.script_name item) ~default:"?")
    (T.outcome item)
    (match T.event item with Some _ -> "present" | None -> "none")
    (String.concat "; "
       (List.map
          (fun (l : T.Trace_log.t) ->
            l.level ^ " "
            ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json l.message))
          (T.logs item)))
    (String.concat "; "
       (List.map
          (fun (e : T.Trace_exception.t) -> e.name ^ ": " ^ e.message)
          (T.exceptions item)))

let () =
  Cloudflare_tail.handle (fun items env _ctx ->
      Cloudflare_worker.Kv.put (Env.kv env) "last"
        (Printf.sprintf "%d item(s): %s" (List.length items)
           (String.concat " | " (List.map describe items))))

let fetch _req env _ctx =
  Lwt.map
    (fun v -> W.Response.text (Option.value v ~default:"nothing yet" ^ "\n"))
    (Cloudflare_worker.Kv.get (Env.kv env) "last")

let () = W.run ~fetch ()
