(** D1 over the Cloudflare REST API ([/query]; API token with "D1: Edit"). *)

include Cloudflare_d1.S

val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> database_id:string -> unit -> t
