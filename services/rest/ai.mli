(** Workers AI over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_ai.module-type-S} over the runner [R].
    [Cloudflare_services_lwt.Ai] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for
    another runner. The API token needs the Workers AI Read permission. *)

(** What every instance gives. *)
module type S = Ai_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
(** [Make (R)] is Workers AI over the runner [R]. *)
