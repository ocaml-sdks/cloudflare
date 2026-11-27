(** Workers KV over the Cloudflare REST API (needs an API token with
    "Workers KV Storage" permissions). Works wherever [Cloudflare_lwt] does. *)

include Cloudflare_kv.S

val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> namespace_id:string -> unit -> t
