(** Workers KV over the Cloudflare REST API, with Lwt (needs an API token
    with "Workers KV Storage" permissions). Works wherever [Cloudflare_lwt]
    does. For Eio and Async: [Cloudflare_services_eio.Kv],
    [Cloudflare_services_async.Kv]. *)

include Cloudflare_services_rest.Kv.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes e.g. [Cloudflare_lwt.Client.from_env ()]. *)
