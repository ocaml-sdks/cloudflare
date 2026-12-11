(* A tail Worker in direct style, with Eio (Cloudflare_worker_eio_bindings.Tail): records
   what it receives from the Worker it tails (../tail_check/producer), in
   KV, after an Eio sleep; GET /last shows it. Run with the producer first:
     wrangler dev -c ../tail_check/producer/wrangler.toml -c wrangler.toml *)

module W = Cloudflare_worker_eio
module T = Cloudflare_worker_bindings.Trace_item

let describe (item : T.t) =
  Printf.sprintf "outcome %s, event %s, logs [%s]" (T.outcome item)
    (match T.event item with Some _ -> "present" | None -> "none")
    (String.concat "; "
       (List.map
          (fun (l : T.Trace_log.t) ->
            l.level ^ " "
            ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json l.message))
          (T.logs item)))

let () =
  Cloudflare_worker_eio_bindings.Tail.handle (fun items env _ctx ->
      Js_of_ocaml_eio.Eio_js.sleep 0.01;
      W.Kv.put (W.Kv.of_env env "KV") "last"
        (Printf.sprintf "%d item(s), recorded from Eio: %s" (List.length items)
           (String.concat " | " (List.map describe items))))

let fetch _req env _ctx =
  W.Response.text
    (Option.value
       (W.Kv.get (W.Kv.of_env env "KV") "last")
       ~default:"nothing yet"
    ^ "\n")

let () = W.run ~fetch ()
