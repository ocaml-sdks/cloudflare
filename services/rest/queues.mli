(** Queues over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_queues.module-type-Producer_ext} and a
    pull consumer over the runner [R]. [Cloudflare_queues_lwt] is
    [Make (Cloudflare_lwt.Runner)], and likewise with Eio and Async: use those
    instances, and [Make] for another runner. The Queues Write permission of
    an API token covers every call. *)

module type S = Queues_intf.S
(** What every instance gives. *)

(** [Make (R)] is Queues over the runner [R]. *)
module Make (R : Cloudflare_runtime.RUNNER) :
  S with module Io = R.Io and type client = R.client
