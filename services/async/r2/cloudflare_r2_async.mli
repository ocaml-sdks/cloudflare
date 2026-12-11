(** R2 over the REST API, with Async, natively. [Cloudflare_r2_lwt] and
    [Cloudflare_r2_eio] are the same with Lwt and Eio. It implements
    {!Cloudflare_r2.module-type-S}, so code written against that interface
    runs with it. A call that fails raises {!Cloudflare_runtime.Error} to
    the current monitor. The Workers R2 Storage Write permission of an API
    token covers every call. *)

open Async_kernel

(** [v] takes a client such as [Cloudflare_async.Client.from_env ()]. *)
include
  Cloudflare_services_rest.R2.S
    with module Io = Cloudflare_async.Io
     and type client := Cloudflare_async.Client.t

val get_stream :
  t ->
  string ->
  (Cloudflare_r2.info * Cloudflare_async.download) option Deferred.t
(** [get_stream bucket key] is what R2 says of the object [key] and its
    content as it arrives, or [None] if there is no such object. The
    download's [body] is a pipe, and its [transfer] says whether the
    content arrived whole, as [Cloudflare_async.download] describes. The
    [size] of the object is 0 when the response has no
    [Content-Length]. *)

val put_stream :
  ?content_type:string ->
  ?length:int ->
  t ->
  string ->
  string Pipe.Reader.t ->
  unit Deferred.t
(** [put_stream bucket key chunks] stores the object [key], whose content
    is read from the pipe [chunks], without holding it in memory. Give
    its [length] in bytes when you know it, to send it as the
    [Content-Length]. *)
