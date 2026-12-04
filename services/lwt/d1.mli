(** D1 over the REST API, with Lwt, wherever [Cloudflare_lwt] runs: natively
    and in Workers. [Cloudflare_services_eio.D1] and
    [Cloudflare_services_async.D1] are the same with Eio and Async. The D1
    Write permission of an API token covers every call. *)

include Cloudflare_services_rest.D1.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes a client such as [Cloudflare_lwt.Client.from_env ()]. *)
