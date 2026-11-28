(** Tail Workers: a Worker named in another Worker's [tail_consumers]
    receives, after each invocation of that Worker, what happened: the
    event, logs ([console.log], …), uncaught exceptions and outcome, as
    {!Trace_item.t}s (generated).

    {[
      let () =
        Cloudflare_tail.handle (fun items _env _ctx ->
            List.iter
              (fun item ->
                List.iter
                  (fun (e : Trace_item.Trace_exception.t) -> prerr_endline e.message)
                  (Trace_item.exceptions item))
              items;
            Lwt.return_unit)
    ]} *)

val handle : (Trace_item.t list -> Cloudflare_worker.env -> Cloudflare_worker.ctx -> unit Lwt.t) -> unit
(** Register the [tail] handler: call during initialisation, before
    [Cloudflare_worker.run]. *)
