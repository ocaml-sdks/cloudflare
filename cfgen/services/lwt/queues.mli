(** Queues over the Cloudflare REST API (API token with "Queues: Edit").
    Works wherever [Cloudflare_lwt] does. For Eio and Async:
    [Cloudflare_services_eio.Queues], [Cloudflare_services_async.Queues]. *)

include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes e.g. [Cloudflare_lwt.Client.from_env ()]. *)
