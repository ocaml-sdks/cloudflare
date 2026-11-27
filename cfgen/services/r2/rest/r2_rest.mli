(** R2 over the Cloudflare REST API (API token with "Workers R2 Storage"
    permissions). Works wherever [Cloudflare_lwt] does. *)

include Cloudflare_r2.S

val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> unit -> t
