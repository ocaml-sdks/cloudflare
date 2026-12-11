(** Workers AI over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_ai.module-type-S} over the runner [R].
    [Cloudflare_ai_lwt] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for
    another runner. The API token needs the Workers AI Read permission. *)

module type S = Ai_intf.S
(** What every instance gives. *)

(** [Make (R)] is Workers AI over the runner [R]. *)
module Make (R : Cloudflare_runtime.RUNNER) :
  S with module Io = R.Io and type client = R.client
