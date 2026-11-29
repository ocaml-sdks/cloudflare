(* Exact counters with a Durable Object: one object per counter name, each
   with its own storage. Unlike KV (see ../kv_counter), an object handles
   its calls one at a time, with consistent storage, so no increment is
   lost.

   GET /some/name  increments the counter "/some/name" and returns it

   The class (Counter) and the Worker calling it are in the same program;
   worker-bundle exports the class (see dune). The method is described
   once, for the implementation and the callers. *)

open Lwt.Syntax
module D = Cloudflare_durable_object
module W = Cloudflare_worker

let increment = D.Method.v "increment" Jsont.int Jsont.int

let () =
  D.define "Counter" (fun state _env ->
      let storage = D.State.storage state in
      D.instance
        ~methods:
          [
            D.implement increment (fun by ->
                (* Storage calls hold back other events (input gates): the
                   read and the write are not interleaved with another
                   increment. *)
                let* n = D.Storage.get storage Jsont.int "count" in
                let n = Option.value n ~default:0 + by in
                let+ () = D.Storage.put storage Jsont.int "count" n in
                n);
          ]
        ())

let fetch req env _ctx =
  match W.Request.path req with
  | "/favicon.ico" -> Lwt.return (W.Response.text ~status:404 "")
  | path ->
      let counter = D.Namespace.get_by_name (Env.counter env) path in
      let+ n = D.Stub.call counter increment 1 in
      W.Response.text (Printf.sprintf "%s: %d\n" path n)

let () = W.run ~fetch ()
