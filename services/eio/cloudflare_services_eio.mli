(** The services over the Cloudflare REST API, with Eio ([Cloudflare_eio]).
    Each [v] takes a {!Cloudflare_eio.Client.t}, e.g.
    [Kv.v ~account_id ~namespace_id (Cloudflare_eio.Client.from_env conn)]. The [Io] of each is
    [Cloudflare_eio.Io] (direct style), so code written against the service
    interfaces ([Cloudflare_kv.S], ...) runs with them. Failures raise
    {!Cloudflare_runtime.Error}. *)

module Kv : sig
  include Cloudflare_services_rest.Kv.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

module R2 : sig
  include Cloudflare_services_rest.R2.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t

  val get_stream : t -> string -> (Cloudflare_r2.info -> Eio.Flow.source_ty Eio.Resource.t -> 'a) -> 'a option
  (** [get_stream bucket key f] calls [f] with the object's body as a flow,
      to be read within [f] (see [Cloudflare_eio.download]); [None] if
      there is no such object. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> _ Eio.Flow.source -> unit
  (** Store an object from a flow, without holding it in memory. Pass
      [length] if known (sent as [Content-Length]). *)
end

module D1 : sig
  include Cloudflare_services_rest.D1.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

module Queues : sig
  include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

module Ai : sig
  include Cloudflare_services_rest.Ai.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> (string -> unit) -> unit
  (** [stream_text ai model input f] calls [f] on each piece of the
      generated text, as the model produces it (the response body is read
      as it arrives). *)
end
