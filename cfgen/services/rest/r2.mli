(** R2 over the REST API (API token with "Workers R2 Storage"
    permissions), for any runner. *)

module type S = R2_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
