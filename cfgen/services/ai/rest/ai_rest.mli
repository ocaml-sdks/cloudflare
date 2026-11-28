(** Workers AI through the Cloudflare REST API
    ([POST /accounts/{account_id}/ai/run/{model}]), anywhere
    [Cloudflare_lwt] runs. The API token needs the "Workers AI Read"
    permission. *)

include Cloudflare_ai.S

val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> unit -> t
