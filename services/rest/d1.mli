(** D1 over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_d1.module-type-S} over the runner [R].
    [Cloudflare_services_lwt.D1] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for another
    runner. The D1 Write permission of an API token covers every call. *)

(** What every instance gives. *)
module type S = D1_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
(** [Make (R)] is D1 over the runner [R]. *)
