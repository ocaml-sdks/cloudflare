(** The services over the Cloudflare REST API, with Async
    ([Cloudflare_async]), e.g. [Kv.v ~auth ~account_id ~namespace_id ()].
    The [Io] of each is [Cloudflare_async.Io], so code written against the
    service interfaces ([Cloudflare_kv.S], ...) runs with them. Failures
    raise {!Cloudflare_runtime.Error} to the current monitor. *)

open Async_kernel

module Kv : sig
  include Cloudflare_kv.S with module Io = Cloudflare_async.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> namespace_id:string -> unit -> t
end

module R2 : sig
  include Cloudflare_r2.S with module Io = Cloudflare_async.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> unit -> t

  val get_stream : t -> string -> (Cloudflare_r2.info * Cloudflare_async.download) option Deferred.t
  (** The object's body as a pipe ([body]; [transfer] tells whether it was
      complete), or [None] if there is no such object. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> string Pipe.Reader.t -> unit Deferred.t
  (** Store an object from a pipe, without holding it in memory. Pass
      [length] if known (sent as [Content-Length]). *)
end

module D1 : sig
  include Cloudflare_d1.S with module Io = Cloudflare_async.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> database_id:string -> unit -> t
end

module Queues : sig
  include Cloudflare_queues.Producer with module Io = Cloudflare_async.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> queue_id:string -> unit -> t

  type lease

  val pull : ?batch_size:int -> ?visibility_timeout_ms:int -> t -> (Cloudflare_queues.message * lease) list Deferred.t
  (** See [Queue_rest.pull]. *)

  val ack : ?retry:(lease * int option) list -> t -> lease list -> unit Deferred.t
  (** See [Queue_rest.ack]. *)
end

module Ai : sig
  include Cloudflare_ai.S with module Io = Cloudflare_async.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> unit -> t
  val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> string Pipe.Reader.t Deferred.t
  (** [stream_text ai model input]: the generated text, piece by piece, as
      the model produces it (the response body is read as it arrives). *)
end
