(** Queues over the REST API (API token with "Queues: Edit"), for any
    runner. *)

module type S = Queues_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
