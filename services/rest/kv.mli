(** Workers KV over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_kv.module-type-Ext} over the runner
    [R]. [Cloudflare_services_lwt.Kv] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for another
    runner. The Workers KV Storage Write permission of an API token covers
    every call. *)

(** What every instance gives. *)
module type S = Kv_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
(** [Make (R)] is KV over the runner [R]. *)
