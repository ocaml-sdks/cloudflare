(** R2 over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_r2.module-type-S} over the runner [R].
    [Cloudflare_services_lwt.R2] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for another
    runner. The Workers R2 Storage Write permission of an API token covers
    every call. *)

(** What every instance gives. *)
module type S = R2_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
(** [Make (R)] is R2 over the runner [R]. *)
