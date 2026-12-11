(* Containers: a Durable Object (Box) with a container (Dockerfile: an
   HTTP server on port 8080). Each route is forwarded to the object:
   /http      start the container if needed, then fetch from its port 8080
   /exec      run a command in it: stdout, stderr, exit code
   /inspect   the container's information
   /destroy   stop it *)
open Lwt.Syntax
module W = Cloudflare_worker
module D = Cloudflare_durable_object
module C = Cloudflare_worker_bindings.Container

let rec fetch_port port req n =
  Lwt.catch
    (fun () -> Cloudflare_worker.Service.fetch port (req ()))
    (fun e ->
      (* the server may not be listening yet *)
      if n = 0 then Lwt.fail e
      else
        Lwt.bind (Js_of_ocaml_lwt.Lwt_js.sleep 0.5) (fun () ->
            fetch_port port req (n - 1)))

let () =
  D.define "Box" (fun state _env ->
      let fetch req =
        let c = Option.get (D.State.container state) in
        match W.Request.path req with
        | "/http" ->
            let was_running = C.running c in
            if not was_running then C.start c;
            let* r =
              fetch_port (C.get_tcp_port c 8080.)
                (fun () -> W.Request.make "http://container/")
                60
            in
            let+ body = W.Response.body r in
            W.Response.text
              (Printf.sprintf
                 "running before: %b, now: %b; GET / on port 8080: [%d] %s"
                 was_running (C.running c) (W.Response.status r) body)
        | "/exec" ->
            let* p =
              C.exec c [ "sh"; "-c"; "echo out; echo err >&2; exit 3" ]
            in
            let* out = C.Exec_process.output p in
            let* code = C.Exec_process.exit_code p in
            Lwt.return
              (W.Response.text
                 (Printf.sprintf
                    "exec: stdout %S, stderr %S, exit code %.0f (exit_code \
                     promise: %.0f)\n"
                    out.stdout out.stderr out.exit_code code))
        | "/inspect" ->
            let+ i = C.inspect c in
            W.Response.text
              (match i with
              | Some i ->
                  Result.get_ok (Jsont_bytesrw.encode_string C.Info.jsont i)
                  ^ "\n"
              | None -> "no information\n")
        | "/destroy" ->
            let+ () = C.destroy c in
            W.Response.text
              (Printf.sprintf "destroyed; running: %b\n" (C.running c))
        | _ -> Lwt.return (W.Response.text ~status:404 "not found\n")
      in
      D.instance ~fetch ())

let fetch req env _ctx =
  Lwt.catch
    (fun () -> D.Stub.fetch (D.Namespace.get_by_name (Env.box env) "box") req)
    (function
      | Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return (W.Response.text ~status:500 ("error: " ^ m ^ "\n"))
      | e -> Lwt.fail e)

let () = W.run ~fetch ()
