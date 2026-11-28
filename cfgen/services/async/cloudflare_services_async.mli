(** The services over the Cloudflare REST API, with Async
    ([Cloudflare_async]), e.g. [Kv.v ~account_id ~namespace_id (Cloudflare_async.Client.from_env ())].
    The [Io] of each is [Cloudflare_async.Io], so code written against the
    service interfaces ([Cloudflare_kv.S], ...) runs with them. Failures
    raise {!Cloudflare_runtime.Error} to the current monitor. *)

open Async_kernel

module Kv : sig
  include Cloudflare_services_rest.Kv.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

module R2 : sig
  include Cloudflare_services_rest.R2.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t

  val get_stream : t -> string -> (Cloudflare_r2.info * Cloudflare_async.download) option Deferred.t
  (** The object's body as a pipe ([body]; [transfer] tells whether it was
      complete), or [None] if there is no such object. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> string Pipe.Reader.t -> unit Deferred.t
  (** Store an object from a pipe, without holding it in memory. Pass
      [length] if known (sent as [Content-Length]). *)
end

module D1 : sig
  include Cloudflare_services_rest.D1.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

module Queues : sig
  include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t
end

module Ai : sig
  include Cloudflare_services_rest.Ai.S with module Io = Cloudflare_async.Io and type client := Cloudflare_async.Client.t

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> string Pipe.Reader.t Deferred.t
  (** [stream_text ai model input]: the generated text, piece by piece, as
      the model produces it (the response body is read as it arrives). *)
end
