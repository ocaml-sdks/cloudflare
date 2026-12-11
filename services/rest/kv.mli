(** Workers KV over the REST API, written once for every runner.

    [Make (R)] implements {!Cloudflare_kv.module-type-Ext} over the runner
    [R]. [Cloudflare_kv_lwt] is [Make (Cloudflare_lwt.Runner)], and
    likewise with Eio and Async: use those instances, and [Make] for another
    runner. The Workers KV Storage Write permission of an API token covers
    every call. *)

module type S = Kv_intf.S
(** What every instance gives. *)

(** [Make (R)] is KV over the runner [R]. *)
module Make (R : Cloudflare_runtime.RUNNER) :
  S with module Io = R.Io and type client = R.client
