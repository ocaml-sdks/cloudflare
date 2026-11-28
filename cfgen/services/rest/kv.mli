(** Workers KV over the REST API, for any runner (needs an API token with
    "Workers KV Storage" permissions). *)

module Make (R : Cloudflare_runtime.RUNNER) : sig
  include Cloudflare_kv.S with module Io = R.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> namespace_id:string -> R.client -> t
end
