(** Sending messages to a queue, through a queue producer binding, in a
    Worker.

    {b Cloudflare Queues} carry messages from producers to a consumer,
    which receives them in batches: in a Worker, with a [queue] handler
    and {!Cloudflare_worker.Queue_batch}. This module implements
    [Cloudflare_queues.Producer_ext], which [Cloudflare_services_lwt.Queues]
    also implements over the REST API, so code written against that
    interface runs in a Worker and natively. *)

include Cloudflare_queues.Producer_ext with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "EVENTS"] is the queue bound as [EVENTS] in the Worker's
    environment. Nothing is checked until the first call. *)

val send_bytes : ?delay_seconds:int -> t -> string -> unit Lwt.t
(** [send_bytes q bytes] sends a message whose body is raw bytes. The
    consumer receives it as [`Bytes bytes]. Only the binding can send such
    messages, not the REST API. [delay_seconds] delays its delivery. *)

(**/**)

val body_of_js : Js_of_ocaml.Js.Unsafe.any -> Cloudflare_queues.body
(** The body of a received message, for [Cloudflare_worker.Queue_batch]. *)
