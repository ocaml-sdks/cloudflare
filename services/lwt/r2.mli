(** R2 over the Cloudflare REST API (API token with "Workers R2 Storage"
    permissions), with Lwt. Works wherever [Cloudflare_lwt] does. For Eio
    and Async: [Cloudflare_services_eio.R2], [Cloudflare_services_async.R2]. *)

include Cloudflare_services_rest.R2.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes e.g. [Cloudflare_lwt.Client.from_env ()]. *)

(** {1 Streaming} *)

val get_stream : t -> string -> (Cloudflare_r2.info * Cloudflare_lwt.download) option Lwt.t
(** The object's body, as it arrives: read [body] to the end, or give up
    with [close] (see [Cloudflare_lwt.download]); [None] if there is no
    such object. *)

val put_stream : ?content_type:string -> ?length:int -> t -> string -> string Lwt_stream.t -> unit Lwt.t
(** Store an object from a stream of chunks, without holding it in memory.
    Pass [length] if known (sent as [Content-Length]). *)
