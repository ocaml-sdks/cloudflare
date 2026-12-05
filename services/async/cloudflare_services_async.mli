(** KV, R2, D1, Queues and Workers AI over Cloudflare's REST API, with
    Async.

    Each module implements the interface of its service, such as
    {!Cloudflare_kv.module-type-S}, with [Io] being [Cloudflare_async.Io],
    so code written against those interfaces runs with these modules. Each
    reaches its service with a [Cloudflare_async.Client.t], which holds the
    credentials and settings of the requests:
    [Kv.v ~account_id ~namespace_id (Cloudflare_async.Client.from_env ())]
    is a KV namespace.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how to use them.

    A call that fails raises {!Cloudflare_runtime.Error} to the current
    monitor. [Cloudflare_services_lwt] and [Cloudflare_services_eio] have
    the same modules for Lwt and Eio. *)

open Async_kernel

(** Workers KV. *)
module Kv : sig
  include Cloudflare_services_rest.Kv.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

(** R2 object storage. *)
module R2 : sig
  include Cloudflare_services_rest.R2.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t

  val get_stream : t -> string -> (Cloudflare_r2.info * Cloudflare_async.download) option Deferred.t
  (** [get_stream bucket key] is what R2 says of the object [key] and its
      content as it arrives, or [None] if there is no such object. The
      download's [body] is a pipe, and its [transfer] says whether the
      content arrived whole, as [Cloudflare_async.download] describes. The
      [size] of the object is 0 when the response has no
      [Content-Length]. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> string Pipe.Reader.t -> unit Deferred.t
  (** [put_stream bucket key chunks] stores the object [key], whose content
      is read from the pipe [chunks], without holding it in memory. Give
      its [length] in bytes when you know it, to send it as the
      [Content-Length]. *)
end

(** D1 databases. *)
module D1 : sig
  include Cloudflare_services_rest.D1.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

(** Queues: sending messages, and pulling them. *)
module Queues : sig
  include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

(** Workers AI. *)
module Ai : sig
  include Cloudflare_services_rest.Ai.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> string Pipe.Reader.t Deferred.t
  (** [stream_text ai name input] runs the text generation model [name] on
      [input], and gives the text as the model produces it, piece by
      piece, in a pipe. Closing the pipe stops the transfer. A transfer
      that breaks off closes the pipe, and raises
      {!Cloudflare_runtime.Error} to the current monitor. *)
end
