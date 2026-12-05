(** KV, R2, D1, Queues and Workers AI over Cloudflare's REST API, with
    Eio, natively.

    Each module implements the interface of its service, such as
    {!Cloudflare_kv.module-type-S}, with [Io] being [Cloudflare_eio.Io], in
    direct style, so code written against those interfaces runs with these
    modules. Each reaches its service with a [Cloudflare_eio.Client.t],
    which holds the connection context, the credentials and the settings
    of the requests:
    [Kv.v ~account_id ~namespace_id (Cloudflare_eio.Client.from_env conn)]
    is a KV namespace, where [conn] comes from [Cloudflare_eio.make].
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how to use them.

    A call that fails raises {!Cloudflare_runtime.Error}.
    [Cloudflare_services_lwt] and [Cloudflare_services_async] have the same
    modules for Lwt and Async. *)

(** Workers KV. *)
module Kv : sig
  include Cloudflare_services_rest.Kv.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

(** R2 object storage. *)
module R2 : sig
  include Cloudflare_services_rest.R2.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t

  val get_stream : t -> string -> (Cloudflare_r2.info -> Eio.Flow.source_ty Eio.Resource.t -> 'a) -> 'a option
  (** [get_stream bucket key f] calls [f] with what R2 says of the object
      [key] and with its content as a flow, as it arrives, and returns
      [f]'s result, or [None] if there is no such object. Read the flow
      within [f], as [Cloudflare_eio.download] describes. The [size] of the
      object is 0 when the response has no [Content-Length]. *)

  val put_stream : ?content_type:string -> ?length:int -> t -> string -> _ Eio.Flow.source -> unit
  (** [put_stream bucket key source] stores the object [key], whose content
      is read from [source], without holding it in memory. Give its
      [length] in bytes when you know it, to send it as the
      [Content-Length]. *)
end

(** D1 databases. *)
module D1 : sig
  include Cloudflare_services_rest.D1.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

(** Queues: sending messages, and pulling them. *)
module Queues : sig
  include Cloudflare_services_rest.Queues.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t
end

(** Workers AI. *)
module Ai : sig
  include Cloudflare_services_rest.Ai.S with module Io = Cloudflare_eio.Io and type client := Cloudflare_eio.Client.t

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> (string -> unit) -> unit
  (** [stream_text ai name input f] runs the text generation model [name]
      on [input], and calls [f] on each piece of the text as the model
      produces it. It returns at the end of the text. *)
end
