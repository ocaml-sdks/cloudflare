(** R2 over the Cloudflare REST API (API token with "Workers R2 Storage"
    permissions), with Lwt. Works wherever [Cloudflare_lwt] does. For Eio
    and Async: [Cloudflare_services_eio.R2], [Cloudflare_services_async.R2]. *)

include Cloudflare_r2.S with module Io = Cloudflare_lwt.Io

val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> unit -> t

(** {1 Streaming} *)

val get_stream : t -> string -> (Cloudflare_r2.info * string Lwt_stream.t) option Lwt.t
(** The object's body as a stream of chunks (read it to the end). *)

val put_stream : ?content_type:string -> ?length:int -> t -> string -> string Lwt_stream.t -> unit Lwt.t
(** Store an object from a stream of chunks, without holding it in memory.
    Pass [length] if known (sent as [Content-Length]). *)
