(** Tail Workers.

    A {b tail Worker} receives, after each invocation of other Workers,
    what happened during it: the event, the logs, the uncaught exceptions
    and the outcome. The Workers to watch name it in their
    [tail_consumers]. {!handle} registers its handler, which gets a list of
    [Cloudflare_worker_bindings.Trace_item.t]s, a generated binding. This
    one prints the exceptions:
    {[
      let () =
        Cloudflare_tail.handle (fun items _env _ctx ->
            let module T = Cloudflare_worker_bindings.Trace_item in
            List.iter
              (fun item ->
                List.iter (fun (e : T.Trace_exception.t) -> prerr_endline e.message) (T.exceptions item))
              items;
            Lwt.return ())
    ]} *)

val handle :
  (Cloudflare_worker_bindings.Trace_item.t list ->
  Cloudflare_worker.env ->
  Cloudflare_worker.ctx ->
  unit Lwt.t) ->
  unit
(** [handle f] registers [f] as the Worker's [tail] handler, which gets the
    trace items of one or more invocations, the environment and the
    context. Call it during initialisation, before
    [Cloudflare_worker.run]; it raises [Invalid_argument] after. When an
    exception escapes [f], it is logged. *)
