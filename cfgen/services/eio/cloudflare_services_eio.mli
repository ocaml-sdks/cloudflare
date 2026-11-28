(** The services over the Cloudflare REST API, with Eio ([Cloudflare_eio]).
    Each [v] takes a [Cloudflare_eio.t] client, e.g.
    [Kv.v ~auth ~account_id ~namespace_id client]. The [Io] of each is
    [Cloudflare_eio.Io] (direct style), so code written against the service
    interfaces ([Cloudflare_kv.S], ...) runs with them. Failures raise
    {!Cloudflare_runtime.Error}. *)

module Kv : sig
  include Cloudflare_kv.S with module Io = Cloudflare_eio.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> namespace_id:string -> Cloudflare_eio.t -> t
end

module R2 : sig
  include Cloudflare_r2.S with module Io = Cloudflare_eio.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> Cloudflare_eio.t -> t

  val get_stream : t -> string -> (Cloudflare_r2.info -> Eio.Flow.source_ty Eio.Resource.t -> 'a) -> 'a option
  (** [get_stream bucket key f] calls [f] with the object's body as a flow,
      to be read within [f] (see [Cloudflare_eio.download]); [None] if
      there is no such object. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> _ Eio.Flow.source -> unit
  (** Store an object from a flow, without holding it in memory. Pass
      [length] if known (sent as [Content-Length]). *)
end

module D1 : sig
  include Cloudflare_d1.S with module Io = Cloudflare_eio.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> database_id:string -> Cloudflare_eio.t -> t
end

module Queues : sig
  include Cloudflare_queues.Producer with module Io = Cloudflare_eio.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> queue_id:string -> Cloudflare_eio.t -> t

  type lease

  val pull : ?batch_size:int -> ?visibility_timeout_ms:int -> t -> (Cloudflare_queues.message * lease) list
  (** See [Queue_rest.pull]. *)

  val ack : ?retry:(lease * int option) list -> t -> lease list -> unit
  (** See [Queue_rest.ack]. *)
end

module Ai : sig
  include Cloudflare_ai.S with module Io = Cloudflare_eio.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> Cloudflare_eio.t -> t
  val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> (string -> unit) -> unit
  (** [stream_text ai model input f] calls [f] on each piece of the
      generated text, as the model produces it (the response body is read
      as it arrives). *)
end
