(** R2 over the REST API, with Eio, natively. [Cloudflare_r2_lwt] and
    [Cloudflare_r2_async] are the same with Lwt and Async. It implements
    {!Cloudflare_r2.module-type-S}, so code written against that interface
    runs with it. A call that fails raises {!Cloudflare_runtime.Error}.
    The Workers R2 Storage Write permission of an API token covers every
    call. *)

(** [v] takes a client such as [Cloudflare_eio.Client.from_env conn],
    where [conn] comes from [Cloudflare_eio.make]. *)
include
  Cloudflare_services_rest.R2.S
    with module Io = Cloudflare_eio.Io
     and type client := Cloudflare_eio.Client.t

val get_stream :
  t ->
  string ->
  (Cloudflare_r2.info -> Eio.Flow.source_ty Eio.Resource.t -> 'a) ->
  'a option
(** [get_stream bucket key f] calls [f] with what R2 says of the object
    [key] and with its content as a flow, as it arrives, and returns
    [f]'s result, or [None] if there is no such object. Read the flow
    within [f], as [Cloudflare_eio.download] describes. The [size] of the
    object is 0 when the response has no [Content-Length]. *)

val put_stream :
  ?content_type:string ->
  ?length:int ->
  t ->
  string ->
  _ Eio.Flow.source ->
  unit
(** [put_stream bucket key source] stores the object [key], whose content
    is read from [source], without holding it in memory. Give its
    [length] in bytes when you know it, to send it as the
    [Content-Length]. *)
