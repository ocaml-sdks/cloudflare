(** Cloudflare Queues.

    Producing: {!module-type:Producer}, implemented by [Cloudflare_worker.Queues]
    (cloudflare-worker), over a queue producer binding inside a Worker, and by
    [Cloudflare_services_lwt.Queues] / [Cloudflare_services_eio.Queues] /
    [Cloudflare_services_async.Queues], over the REST API, anywhere.

    Consuming: in a Worker, with a [queue] handler
    ([Cloudflare_worker.run ~queue]); elsewhere, with an HTTP pull consumer
    ([Cloudflare_services_lwt.Queues.pull] and [Cloudflare_services_lwt.Queues.ack]).
    Both give {!message}s. Note: sending a bare JSON string
    ([`Json (Jsont.Json.string s)]) is delivered as [`Text s] in a Worker
    consumer because the Workers runtime deserializes JSON strings to JS
    strings without exposing the content type.

    Failures are failures of [Io] with exception
    {!Cloudflare_runtime.Error}. *)

type payload = [ `Text of string | `Json of Jsont.json ]
(** What both ways of producing support. Raw bytes can only be sent through
    the binding ([Cloudflare_worker.Queues.send_bytes]). *)

type body = [ payload | `Bytes of string ]

type message = {
  id : string;
  timestamp_ms : float;  (** When the message was sent. *)
  attempts : int;  (** Delivery attempts, starting at 1. *)
  body : body;
}

module type Producer = sig
  module Io : Cloudflare_runtime.IO
  (** E.g. [Cloudflare_lwt.Io] for the Lwt implementations. *)

  type t
  (** A queue. *)

  val send : ?delay_seconds:int -> t -> payload -> unit Io.t

  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Io.t
  (** At most 100 messages. *)
end

(** {!module-type:Producer} and operations defined in terms of it, which
    the instances ([Cloudflare_worker.Queues],
    [Cloudflare_services_lwt.Queues], ...) have. *)
module type Producer_ext = sig
  include Producer

  val send_json : ?delay_seconds:int -> t -> 'a Jsont.t -> 'a -> unit Io.t
  (** A value, as JSON. *)

  val send_batch_json : ?delay_seconds:int -> t -> 'a Jsont.t -> 'a list -> unit Io.t
end

(** The operations of {!module-type:Producer_ext}, for another
    implementation of {!module-type:Producer}. *)
module Make_producer (P : Producer) : Producer_ext with module Io = P.Io and type t = P.t

val json : 'a Jsont.t -> message -> 'a
(** The body of a received message, decoded with a codec. A [`Text s] body
    is the JSON string [s] (see above) or, failing that, the JSON text [s]
    (a JSON message pulled without its content type). Raises
    [Cloudflare_runtime.Error (Runtime _)] if it does not decode, or if
    the body is bytes. *)
