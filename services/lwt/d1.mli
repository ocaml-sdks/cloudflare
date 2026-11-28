(** D1 over the Cloudflare REST API, with Lwt ([/query]; API token with "D1:
    Edit"). For Eio and Async: [Cloudflare_services_eio.D1],
    [Cloudflare_services_async.D1]. *)

include Cloudflare_services_rest.D1.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes e.g. [Cloudflare_lwt.Client.from_env ()]. *)
