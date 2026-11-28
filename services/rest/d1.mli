(** D1 over the REST API ([/query]; API token with "D1: Edit"), for any
    runner. *)

module type S = D1_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
