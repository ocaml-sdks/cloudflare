(** Cloudflare Queues: sending messages, with one interface implemented
    through a Worker's binding and through the REST API, and the messages
    that consumers receive.

    A {b producer} sends messages to a queue. A Worker sends them through
    its producer binding, [Cloudflare_worker.Queues], and any program
    through the REST API, with [Cloudflare_services_lwt.Queues],
    [Cloudflare_services_eio.Queues] or [Cloudflare_services_async.Queues].
    Each implements {!module-type:Producer}, so code written against
    {!module-type:Producer} runs with any of them.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how.

    A {b consumer} receives the messages. A Worker consumes a queue with
    the [queue] handler of [Cloudflare_worker.run]. Any other program
    pulls messages over the REST API and acknowledges them, with
    [Cloudflare_services_lwt.Queues.pull] and
    [Cloudflare_services_lwt.Queues.ack] or their Eio and Async
    counterparts. Both kinds of consumers get {!message}s.

    A call that fails is a failure of the implementation's [Io], with
    {!Cloudflare_runtime.Error}. *)

type payload = [ `Text of string | `Json of Jsont.json ]
(** The body of a message to send, as text or as JSON. To send raw bytes,
    use the binding's [Cloudflare_worker.Queues.send_bytes], since the REST
    API cannot. *)

type body = [ payload | `Bytes of string ]
(** The body of a received message.

    A Worker consumer receives a message sent as [`Json (Jsont.Json.string
    s)], a JSON string, as [`Text s], since the Workers runtime turns it
    into a JavaScript string. {!json} decodes it all the same. *)

type message = {
  id : string;  (** The message's identifier. *)
  timestamp_ms : float;  (** When the message was sent, in milliseconds since the epoch. *)
  attempts : int;  (** How many times the message has been delivered, this time included, from 1. *)
  body : body;  (** What was sent. *)
}
(** A received message. *)

(** {1 Producers} *)

(** What every implementation gives. *)
module type Producer = sig
  module Io : Cloudflare_runtime.IO
  (** The implementation's I/O library, such as [Cloudflare_lwt.Io] for
      the Lwt implementations. Code that uses only [Io] works with any
      implementation. *)

  type t
  (** A queue. *)

  val send : ?delay_seconds:int -> t -> payload -> unit Io.t
  (** [send queue payload] sends a message. With [delay_seconds], it is
      delivered no earlier than that many seconds from now, at most
      86,400, a day. *)

  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Io.t
  (** [send_batch queue payloads] sends at most 100 messages at once, with
      the same [delay_seconds] as {!send}. An empty list sends nothing. *)
end

(** {!module-type:Producer}, with functions written in terms of it. Every
    implementation in this project has them. *)
module type Producer_ext = sig
  include Producer

  val send_json : ?delay_seconds:int -> t -> 'a Jsont.t -> 'a -> unit Io.t
  (** [send_json queue codec v] sends [v], encoded as JSON with [codec].
      Fails with [Invalid_argument] if [v] cannot be encoded. *)

  val send_batch_json : ?delay_seconds:int -> t -> 'a Jsont.t -> 'a list -> unit Io.t
  (** [send_batch_json queue codec vs] sends each of [vs], encoded as JSON
      with [codec], as {!send_batch} does. Fails with [Invalid_argument],
      sending nothing, if one of them cannot be encoded. *)
end

(** [Make_producer (P)] adds the functions of {!module-type:Producer_ext}
    to [P], another implementation of {!module-type:Producer}. *)
module Make_producer (P : Producer) : Producer_ext with module Io = P.Io and type t = P.t

(** {1 Consumers} *)

val json : 'a Jsont.t -> message -> 'a
(** [json codec m] is the body of the message [m], decoded with [codec].
    A [`Text s] body is decoded as the JSON string [s], as a Worker
    consumer receives a JSON string, or failing that as the JSON text [s],
    as a pull consumer receives a JSON message that was sent without its
    content type. Raises [Cloudflare_runtime.Error (Runtime msg)] if the
    body does not decode, or if it is bytes. *)
