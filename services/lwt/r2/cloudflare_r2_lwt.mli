(** R2 over the REST API, with Lwt, wherever [Cloudflare_lwt] runs:
    natively and in Workers. [Cloudflare_r2_eio] and [Cloudflare_r2_async]
    are the same with Eio and Async. It implements
    {!Cloudflare_r2.module-type-S}, so code written against that interface
    runs with it. A call that fails makes its promise fail with
    {!Cloudflare_runtime.Error}. The Workers R2 Storage Write permission
    of an API token covers every call. *)

(** [v] takes a client such as [Cloudflare_lwt.Client.from_env ()]. *)
include
  Cloudflare_services_rest.R2.S
    with module Io = Cloudflare_lwt.Io
     and type client := Cloudflare_lwt.Client.t

(** {1 Streaming}

    For objects too large to hold in memory. *)

val get_stream :
  t -> string -> (Cloudflare_r2.info * Cloudflare_lwt.download) option Lwt.t
(** [get_stream bucket key] is what R2 says of the object [key] and its
    content as it arrives, or [None] if there is no such object. Read the
    download's [body] to the end, or give up on it with its [close], as
    [Cloudflare_lwt.download] describes. The [size] of the object is 0 when
    the response has no [Content-Length]. *)

val put_stream :
  ?content_type:string ->
  ?length:int ->
  t ->
  string ->
  string Lwt_stream.t ->
  unit Lwt.t
(** [put_stream bucket key chunks] stores the object [key], whose content
    is the chunks of [chunks], in order, without holding it in memory.
    Give its [length] in bytes when you know it, to send it as the
    [Content-Length]. *)
