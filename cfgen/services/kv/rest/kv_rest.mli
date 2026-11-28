(** Workers KV over the Cloudflare REST API, with Lwt (needs an API token
    with "Workers KV Storage" permissions). Works wherever [Cloudflare_lwt]
    does. For Eio and Async: [Cloudflare_services_eio.Kv],
    [Cloudflare_services_async.Kv]. *)

include Cloudflare_kv.S with module Io = Cloudflare_lwt.Io

val v : account_id:string -> namespace_id:string -> Cloudflare_lwt.Client.t -> t
(** E.g. [v ~account_id ... (Cloudflare_lwt.Client.from_env ())]. *)
