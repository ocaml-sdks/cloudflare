(** D1 over the Cloudflare REST API, with Lwt ([/query]; API token with "D1:
    Edit"). For Eio and Async: [Cloudflare_services_eio.D1],
    [Cloudflare_services_async.D1]. *)

include Cloudflare_d1.S with module Io = Cloudflare_lwt.Io

val v : account_id:string -> database_id:string -> Cloudflare_lwt.Client.t -> t
(** E.g. [v ~account_id ... (Cloudflare_lwt.Client.from_env ())]. *)
