(** Writing a Cloudflare Worker in OCaml.

    {[
      let () =
        Cloudflare_worker.run
          ~fetch:(fun req env _ctx ->
            Lwt.return (Cloudflare_worker.Response.text ("Hello from " ^ Cloudflare_worker.Request.path req)))
          ()
    ]}

    Build the program with js_of_ocaml or wasm_of_ocaml, then turn the
    output into a Worker with [worker-bundle] (see [worker/bundle]),
    which adds the JavaScript entry point and the wasm_of_ocaml loader shim. *)

open Js_of_ocaml

type request = Fetch.request Js.t
type response = Fetch.response Js.t

type env = Js.Unsafe.any
(** The Worker's bindings ([env]). [cloudflare-gen-env] generates typed accessors
    from the wrangler configuration. *)

type ctx
(** The execution context. *)

val wait_until : ctx -> unit Lwt.t -> unit
(** Keep the Worker alive until the thread terminates, after the response
    has been sent. Failures are logged. *)

module Request : sig
  type t = request

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t

  val make : ?meth:string -> ?headers:(string * string) list -> ?body:string -> string -> request
  (** [make url]: a request, e.g. for {!fetch} or a Durable Object.
      [meth] defaults to [GET]. *)

  val url : request -> string
  val meth : request -> string
  val path : request -> string
  val query : request -> string -> string option
  val header : request -> string -> string option
  val body : request -> string Lwt.t  (** The body, as bytes. *)
  val body_stream : request -> Cloudflare_stream.t option  (** The body, as a stream ([None] if no body). *)
  val json : 'a Jsont.t -> request -> 'a Lwt.t
  (** Fails with [Cloudflare_runtime.Error (Runtime msg)] if undecodable
      ([msg] is one line). Failing bindings raise [Runtime] errors too: to
      answer a body that does not decode with a 400, and nothing else,
      decode {!body} with [Cloudflare_runtime.decode_json]. *)
end

(** WebSockets.

    A server creates a {!Websocket.pair}, answers the request with
    {!Response.websocket}[ client] and uses [server]: {!Websocket.accept}
    it and handle its events here, or, in a Durable Object, hand it to
    [Cloudflare_durable_object.State.accept_websocket] (hibernation: the
    object can be evicted while the connection stays open). A client gets
    its end from the response to a request with [Upgrade: websocket]
    ({!Websocket.of_response}, {!Websocket.connect}). *)
module Websocket : sig
  type t
  type message = Text of string | Binary of string

  val pair : unit -> t * t
  (** [(client, server)]. *)

  val accept : t -> unit
  (** Start delivering events (not for hibernatable sockets). *)

  val send : t -> message -> unit
  (** Raises [Cloudflare_lwt.Error] if the socket is not open. *)

  val send_json : t -> 'a Jsont.t -> 'a -> unit
  (** A value, as a JSON text message. *)

  val json : 'a Jsont.t -> message -> 'a
  (** A message, decoded as JSON. Raises [Cloudflare_runtime.Error
      (Runtime _)] if it does not decode. *)

  val close : ?code:int -> ?reason:string -> t -> unit

  type ready_state = Connecting | Open | Closing | Closed

  val ready_state : t -> ready_state

  (** {2 Events}

      Handlers are called one at a time, in order. An exception escaping a
      handler is logged. *)

  type close_event = { code : int; reason : string; was_clean : bool }

  val on_message : t -> (message -> unit Lwt.t) -> unit
  val on_close : t -> (close_event -> unit Lwt.t) -> unit
  val on_error : t -> (string -> unit Lwt.t) -> unit

  (** {2 Attachments}

      A small value kept with the socket, which survives the hibernation
      of a Durable Object (unlike its OCaml state). *)

  val set_attachment : t -> 'a Jsont.t -> 'a -> unit
  val attachment : t -> 'a Jsont.t -> 'a option

  (** {2 Clients} *)

  val of_response : response -> t option
  (** The socket of a [101] response (not accepted yet). *)

  val connect : ?headers:(string * string) list -> ?fetch:(request -> response Lwt.t) -> string -> t Lwt.t
  (** [connect url]: send a request with [Upgrade: websocket] (with
      [fetch], default {!val-fetch}; e.g. a Durable Object's
      [Stub.fetch]) and accept the socket of the response. Raises
      [Cloudflare_lwt.Error] if the server does not upgrade. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t

  val message_of_any : Js_of_ocaml.Js.Unsafe.any -> message
  (** A message from JS (a string, an [ArrayBuffer] or a view). *)

  val close_event_of_any :
    Js_of_ocaml.Js.Unsafe.any -> Js_of_ocaml.Js.Unsafe.any -> Js_of_ocaml.Js.Unsafe.any -> close_event
  (** From JS [code], [reason] and [wasClean]. *)
end

module Response : sig
  type t = response

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t

  val make : ?status:int -> ?headers:(string * string) list -> string -> response
  (** A response whose body is the given bytes. *)

  val text : ?status:int -> ?headers:(string * string) list -> string -> response
  (** [Content-Type: text/plain; charset=utf-8]. *)

  val json : ?status:int -> ?headers:(string * string) list -> 'a Jsont.t -> 'a -> response

  val stream : ?status:int -> ?headers:(string * string) list -> Cloudflare_stream.t -> response
  (** A streamed body: sent as it is read, not held in memory. *)

  val websocket : ?headers:(string * string) list -> Websocket.t -> response
  (** [101 Switching Protocols], handing the client end of a
      {!Websocket.pair} to the client. *)

  (** {2 Reading responses}

      E.g. from {!val-fetch}. *)

  val clone : response -> response
  (** A copy, e.g. to both cache and send a response (bodies can be read
      once). *)

  val status : response -> int
  val header : response -> string -> string option
  val body : response -> string Lwt.t  (** The body, as bytes. *)
  val body_stream : response -> Cloudflare_stream.t option
end

val fetch : request -> response Lwt.t
(** An outgoing request, with the global [fetch]. A network failure is
    [Cloudflare_lwt.Error (Runtime _)]; HTTP error statuses are responses. *)

val var : env -> string -> string option
(** A plain-text variable or secret of the environment. *)

type scheduled_event = { cron : string; scheduled_time : float  (** ms since the epoch *) }

(** A batch of messages delivered to a queue consumer. Messages neither
    acknowledged nor retried are acknowledged if the handler succeeds, and
    retried if it fails. *)
module Queue_batch : sig
  type t
  type message

  val queue : t -> string
  (** The queue's name. *)

  val messages : t -> message list
  val message : message -> Cloudflare_queues.message
  val ack : message -> unit
  val retry : ?delay_seconds:int -> message -> unit
  val ack_all : t -> unit
  val retry_all : ?delay_seconds:int -> t -> unit
end

(** The Cache API: responses cached in the data center, keyed by request
    URL (only GET requests). *)
module Cache : sig
  type t

  val default : unit -> t
  (** The zone's cache ([caches.default]), shared with [fetch]. *)

  val open_ : string -> t Lwt.t
  (** A namespace of its own. *)

  val match_ : ?ignore_method:bool -> t -> request -> response option Lwt.t
  val put : t -> request -> response -> unit Lwt.t
  (** Consumes the response's body: cache a {!Response.clone} to send the
      response as well. Its [Cache-Control] headers apply. *)

  val delete : ?ignore_method:bool -> t -> request -> bool Lwt.t
  (** Whether a response was cached. *)
end

(** For libraries that add entry points (e.g. Durable Object classes, in
    [Cloudflare_durable_object]). *)
module Exports : sig
  val add : string -> string -> Js_of_ocaml.Js.Unsafe.any -> unit
  (** [add kind name v]: handed to the JS entry point as
      [handlers[kind][name]] when {!run} is called. Raises [Failure] after
      {!run}. Kind ["extraHandlers"] adds a handler of the default
      entrypoint (e.g. [email], [tail]), called with the event, [env] and
      [ctx]. *)

  val ctx_of_any : Js_of_ocaml.Js.Unsafe.any -> ctx
end

val run :
  ?fetch:(request -> env -> ctx -> response Lwt.t) ->
  ?methods:(env * ctx) Cloudflare_rpc.handler list ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit Lwt.t) ->
  ?queue:(Queue_batch.t -> env -> ctx -> unit Lwt.t) ->
  unit ->
  unit
(** Register the handlers; call once, at the end of initialisation.
    [methods] are RPC methods of the Worker, for Workers bound to it as a
    service ([Cloudflare_worker.Service.call]). An
    exception escaping [fetch] is logged and answered with a 500; one
    escaping [scheduled] or [queue] is logged and makes the invocation fail
    (for [queue], the batch is retried).

    The Worker fails to start if [run] is not called during
    initialisation. *)

(** {1 Storage and service bindings}

    KV, R2, D1, Queues (producers) and Workers AI through the Worker's
    bindings, implementing the interfaces of [cloudflare-services]
    ([Cloudflare_kv.S], ...): e.g. [Cloudflare_worker.Kv.of_env env "MY_KV"].
    The same interfaces over the REST API: [Cloudflare_services_lwt]. *)

module Kv = Kv
module R2 = R2
module D1 = D1
module Queues = Queues
module Ai = Ai

(** {1 Other bindings} *)

module Service = Service
module Rate_limit = Rate_limit
module Analytics_engine = Analytics_engine
