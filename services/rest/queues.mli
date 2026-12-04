(** Queues over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_queues.module-type-Producer_ext} and a
    pull consumer over the runner [R]. [Cloudflare_services_lwt.Queues] is
    [Make (Cloudflare_lwt.Runner)], and likewise with Eio and Async: use those
    instances, and [Make] for another runner. The Queues Write permission of
    an API token covers every call. *)

(** What every instance gives. *)
module type S = Queues_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
(** [Make (R)] is Queues over the runner [R]. *)
