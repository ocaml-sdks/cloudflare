(** D1 over the REST API ([/query]; API token with "D1: Edit"), for any
    runner. *)

module Make (R : Cloudflare_runtime.RUNNER) : sig
  include Cloudflare_d1.S with module Io = R.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> database_id:string -> R.client -> t
end
