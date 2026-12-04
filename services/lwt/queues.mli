(** Queues, as a producer and a pull consumer, over the REST API, with
    Lwt, wherever [Cloudflare_lwt] runs: natively and in Workers.
    [Cloudflare_services_eio.Queues] and [Cloudflare_services_async.Queues]
    are the same with Eio and Async. The API token needs the Queues Write
    permission. *)

include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes a client such as [Cloudflare_lwt.Client.from_env ()]. *)
