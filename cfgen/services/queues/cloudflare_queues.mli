(** Cloudflare Queues.

    Producing: {!module-type:Producer}, implemented by [Queue_binding]
    (cloudflare-worker.queues), over a queue producer binding inside a
    Worker, and by [Queue_rest] (cloudflare-services.queues.rest), over the
    REST API, anywhere.

    Consuming: in a Worker, with a [queue] handler
    ([Cloudflare_worker.run ~queue]); elsewhere, with an HTTP pull consumer
    ([Queue_rest.pull] and [Queue_rest.ack]). Both give {!message}s.

    Failures are Lwt failures with exception [Cloudflare_lwt.Error]. *)

type payload = [ `Text of string | `Json of Jsont.json ]
(** What both ways of producing support. Raw bytes can only be sent through
    the binding ([Queue_binding.send_bytes]). *)

type body = [ payload | `Bytes of string ]

type message = {
  id : string;
  timestamp_ms : float;  (** When the message was sent. *)
  attempts : int;  (** Delivery attempts, starting at 1. *)
  body : body;
}

module type Producer = sig
  type t
  (** A queue. *)

  val send : ?delay_seconds:int -> t -> payload -> unit Lwt.t

  val send_batch : ?delay_seconds:int -> t -> payload list -> unit Lwt.t
  (** At most 100 messages. *)
end
