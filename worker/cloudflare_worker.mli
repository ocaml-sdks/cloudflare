(** Write Cloudflare Workers in OCaml.

    A {b Worker} is a program that Cloudflare runs on its servers, close to
    the users, in response to events: HTTP requests, cron triggers, queue
    messages. This module registers a Worker's {b handlers}, the functions
    that the runtime calls for each event, with {!run}. It also reads
    requests, builds responses, sends requests of its own, and gives access
    to the Worker's bindings: KV, R2, D1, Queues, Workers AI and a few
    others.

    This Worker answers every request with a greeting:
    {[
      let () =
        Cloudflare_worker.run
          ~fetch:(fun req _env _ctx ->
            Lwt.return (Cloudflare_worker.Response.text ("Hello from " ^ Cloudflare_worker.Request.path req)))
          ()
    ]}

    Compile the program with js_of_ocaml or wasm_of_ocaml, then turn the
    output into a Worker with [worker-bundle], which adds the JavaScript
    entry point that loads the program and passes it the events.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/workers.html}Writing
    Workers} shows how to build and bundle a Worker, with an example for
    each part of this module.

    Workers forbid random numbers, timers and I/O during initialisation,
    outside any handler: do these in the handlers.

    When a call to the runtime fails, such as a binding call or an
    outgoing request, the promise fails with
    [Cloudflare_lwt.Error (Runtime msg)], where [msg] is the message of the
    JavaScript error. *)

open Js_of_ocaml

type request = Fetch.request Js.t
(** A request, as the runtime's JavaScript [Request] object. {!Request}
    reads and makes requests. *)

type response = Fetch.response Js.t
(** A response, as the runtime's JavaScript [Response] object.
    {!Response} makes and reads responses. *)

type env = Js.Unsafe.any
(** The Worker's {b environment}, which holds its {b bindings}: the KV
    namespaces, databases, secrets and other resources that the Worker's
    wrangler configuration gives it access to. Each binding module's
    [of_env] takes a binding from it by name, and {!var} reads a variable.
    [cloudflare-gen-env] generates an [Env] module with a typed function
    for each binding of the configuration. *)

type ctx
(** The {b execution context} of an event, which each handler receives.
    {!wait_until} uses it. *)

val wait_until : ctx -> unit Lwt.t -> unit
(** [wait_until ctx p] keeps the Worker running until [p] terminates, after
    the response has been sent. Use it for work that the response does not
    wait for, such as sending logs to another service. If [p] fails, its
    exception is logged. *)

(** {1 Requests} *)

(** Reading requests, and making them. *)
module Request : sig
  type t = request
  (** A request. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The request as a JavaScript value, to pass to JavaScript code. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** [of_any v] is the JavaScript [Request] object [v]. Nothing is
      checked. *)

  val make :
    ?meth:string ->
    ?headers:(string * string) list ->
    ?body:string ->
    string ->
    request
  (** [make url] is a request for [url], to send with {!fetch}, to another
      Worker or to a Durable Object. [meth] is its method, [GET] by
      default, and [body] its body, as bytes. *)

  val url : request -> string
  (** The request's full URL. *)

  val meth : request -> string
  (** The request's method, such as [GET] or [POST]. *)

  val path : request -> string
  (** The path of the request's URL, such as [/notes/42], as it appears in
      the URL: percent-encoded characters are not decoded. *)

  val query : request -> string -> string option
  (** [query req name] is the decoded value of the query parameter [name],
      or [None] if the URL has none. When the parameter appears several
      times, this is its first value. *)

  val header : request -> string -> string option
  (** [header req name] is the value of the header [name], whose case does
      not matter. Several headers of that name are joined with commas. *)

  val body : request -> string Lwt.t
  (** Reads the whole body, as bytes. It is empty when the request has no
      body. A body can be read only once, whether by [body],
      {!body_stream} or {!json}. *)

  val body_stream : request -> Cloudflare_stream.t option
  (** The body as a stream, to pass on without holding it all in memory,
      or [None] when the request has no body. *)

  val json : 'a Jsont.t -> request -> 'a Lwt.t
  (** [json codec req] reads the body and decodes it as JSON with [codec].
      When the body does not decode, the promise fails with
      [Cloudflare_lwt.Error (Runtime msg)], where [msg] is a one-line
      message. A failing binding call fails with the same exception, so
      [json] cannot tell a client's mistake from a server error. To answer
      a bad body with a 400, decode {!body} with
      [Cloudflare_runtime.decode_json], which returns a result. *)
end

(** {1 WebSockets} *)

(** WebSocket servers and clients.

    A WebSocket server makes a {!Websocket.pair} of connected sockets, answers the
    request with one end, using {!Response.websocket}, and keeps the other.
    This one echoes every message:
    {[
      let echo _req _env _ctx =
        let module Ws = Cloudflare_worker.Websocket in
        let client, server = Ws.pair () in
        Ws.accept server;
        Ws.on_message server (fun msg -> Ws.send server msg; Lwt.return ());
        Lwt.return (Cloudflare_worker.Response.websocket client)
    ]}

    In a Durable Object, give the server's socket to
    [Cloudflare_durable_object.State.accept_websocket] instead of
    {!Websocket.accept}: the socket then {b hibernates}, which means that the object
    can leave memory while the connection stays open. A Worker can also be
    a client, with {!Websocket.connect}. *)
module Websocket : sig
  type t
  (** One end of a WebSocket connection. *)

  type message =
    | Text of string
    | Binary of string  (** A message: text, or binary data held in a string. *)

  val pair : unit -> t * t
  (** [pair ()] is [(client, server)], two connected sockets. Send [client]
      to the client with {!Response.websocket}, and use [server]. *)

  val accept : t -> unit
  (** Starts delivering the socket's events to its handlers, and lets the
      Worker send messages. Do not call it on a socket that a Durable
      Object accepts with
      [Cloudflare_durable_object.State.accept_websocket]. *)

  val send : t -> message -> unit
  (** Sends a message. Raises [Cloudflare_lwt.Error] if the socket is not
      open. *)

  val send_json : t -> 'a Jsont.t -> 'a -> unit
  (** [send_json ws codec v] sends [v], encoded as JSON with [codec], in a
      text message. Raises [Invalid_argument] if [v] cannot be encoded,
      and [Cloudflare_lwt.Error] if the socket is not open. *)

  val json : 'a Jsont.t -> message -> 'a
  (** [json codec msg] decodes the text or binary message [msg] as JSON
      with [codec]. Raises [Cloudflare_lwt.Error (Runtime msg)] if it does
      not decode. *)

  val close : ?code:int -> ?reason:string -> t -> unit
  (** Closes the connection, sending [code] and [reason] to the other end.
      With a [reason] and no [code], the code is 1000, a normal
      closure. *)

  type ready_state =
    | Connecting
    | Open
    | Closing
    | Closed
        (** The states of a connection, as the WebSocket standard defines
      them. *)

  val ready_state : t -> ready_state
  (** The current state of the connection. *)

  (** {2 Events}

      These functions add handlers to a socket that the Worker accepted
      with {!accept} or opened with {!connect}. The handlers of a socket
      are called one at a time, in the order of the events: a handler
      starts once the previous one's promise has resolved. An exception
      that escapes a handler is logged, and the next event is handled as
      usual. *)

  type close_event = {
    code : int;  (** The close code, 1005 when the other end sent none. *)
    reason : string;  (** The reason, which may be empty. *)
    was_clean : bool;  (** Whether the closing handshake completed. *)
  }
  (** How a connection closed. *)

  val on_message : t -> (message -> unit Lwt.t) -> unit
  (** [on_message ws f] calls [f] on each message that arrives. *)

  val on_close : t -> (close_event -> unit Lwt.t) -> unit
  (** [on_close ws f] calls [f] when the other end closes the
      connection. *)

  val on_error : t -> (string -> unit Lwt.t) -> unit
  (** [on_error ws f] calls [f] with the error's message when the
      connection fails. *)

  (** {2 Attachments}

      An {b attachment} is a small value stored with a socket. It survives
      when a Durable Object hibernates, unlike the object's OCaml values,
      so it is where per-connection state belongs. *)

  val set_attachment : t -> 'a Jsont.t -> 'a -> unit
  (** [set_attachment ws codec v] stores [v] with [ws], encoded with
      [codec], in place of the previous attachment. Raises
      [Invalid_argument] if [v] cannot be encoded. *)

  val attachment : t -> 'a Jsont.t -> 'a option
  (** [attachment ws codec] is the value stored with [ws], decoded with
      [codec], or [None] if there is none. Raises [Cloudflare_lwt.Error] if
      it does not decode. *)

  (** {2 Clients} *)

  val of_response : response -> t option
  (** [of_response r] is the socket of a [101 Switching Protocols]
      response, not yet accepted, or [None] if [r] has none. {!connect}
      does the same work and accepts the socket. *)

  val connect :
    ?headers:(string * string) list ->
    ?fetch:(request -> response Lwt.t) ->
    string ->
    t Lwt.t
  (** [connect url] sends a request to [url] with [Upgrade: websocket],
      plus [headers], and returns the socket of the response, accepted.
      [fetch] sends the request, {!val-fetch} by default: pass a Durable
      Object's [Stub.fetch] to connect to the object. The promise fails
      with [Cloudflare_lwt.Error] if the server does not switch to the
      WebSocket protocol. *)

  (** {2 JavaScript values}

      For libraries that handle WebSocket events coming from JavaScript,
      such as [Cloudflare_durable_object]. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The socket, as the runtime's JavaScript [WebSocket] object. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** [of_any v] is the JavaScript [WebSocket] object [v]. Nothing is
      checked. *)

  val message_of_any : Js_of_ocaml.Js.Unsafe.any -> message
  (** [message_of_any data] is the message whose JavaScript data is [data]:
      a string for a text message, an [ArrayBuffer] or a typed array for a
      binary one. Raises [Cloudflare_lwt.Error] for any other value. *)

  val close_event_of_any :
    Js_of_ocaml.Js.Unsafe.any ->
    Js_of_ocaml.Js.Unsafe.any ->
    Js_of_ocaml.Js.Unsafe.any ->
    close_event
  (** [close_event_of_any code reason was_clean] is the close event made of
      these three JavaScript values, as a [close] event carries them. *)
end

(** {1 Responses} *)

(** Making responses, and reading them. *)
module Response : sig
  type t = response
  (** A response. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The response as a JavaScript value, to pass to JavaScript code. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** [of_any v] is the JavaScript [Response] object [v]. Nothing is
      checked. *)

  val make :
    ?status:int -> ?headers:(string * string) list -> string -> response
  (** [make body] is a response whose body is the bytes [body]. Its
      [status] is 200 by default. An empty [body] gives a response without
      a body, which statuses such as 204 and 304 require. *)

  val text :
    ?status:int -> ?headers:(string * string) list -> string -> response
  (** [text s] is a response with the text [s], and the header
      [Content-Type: text/plain; charset=utf-8] unless [headers] has a
      [Content-Type]. *)

  val json :
    ?status:int ->
    ?headers:(string * string) list ->
    'a Jsont.t ->
    'a ->
    response
  (** [json codec v] is a response with [v] encoded as JSON with [codec],
      and the header [Content-Type: application/json] unless [headers] has
      a [Content-Type]. Raises [Invalid_argument] if [v] cannot be
      encoded. *)

  val stream :
    ?status:int ->
    ?headers:(string * string) list ->
    Cloudflare_stream.t ->
    response
  (** [stream s] is a response whose body is read from [s] while it is
      sent, so that the Worker never holds it all in memory. *)

  val websocket : ?headers:(string * string) list -> Websocket.t -> response
  (** [websocket client] is a [101 Switching Protocols] response that hands
      [client], one end of a {!Websocket.pair}, to the client. *)

  (** {2 Reading responses}

      Responses that {!val-fetch}, the {!Cache} or another Worker
      return. *)

  val clone : response -> response
  (** A copy of the response. A body can be read only once, so clone a
      response to both cache it and send it, for instance. *)

  val status : response -> int
  (** The status code, such as 200 or 404. *)

  val header : response -> string -> string option
  (** [header r name] is the value of the header [name], whose case does
      not matter. Several headers of that name are joined with commas. *)

  val body : response -> string Lwt.t
  (** Reads the whole body, as bytes. It is empty when the response has no
      body. *)

  val body_stream : response -> Cloudflare_stream.t option
  (** The body as a stream, or [None] when the response has no body. *)
end

(** {1 Outgoing requests} *)

val fetch : request -> response Lwt.t
(** [fetch req] sends [req] and returns the response. A response with an
    error status, such as 404 or 500, is a response like any other: the
    promise fails, with [Cloudflare_lwt.Error (Runtime msg)], only when no
    response comes, such as on a network failure. To send a request to
    another Worker through a service binding, use {!Service.fetch}. *)

(** {1 Variables and secrets} *)

val var : env -> string -> string option
(** [var env name] is the value of the variable or secret [name], or [None]
    if there is none. A variable whose value is JSON rather than a string
    gives [None] too. *)

(** {1 Cron triggers and queues} *)

type scheduled_event = {
  cron : string;  (** The pattern of the trigger, such as ["*/5 * * * *"]. *)
  scheduled_time : float;
      (** The time for which it was scheduled, in milliseconds since the Unix epoch. *)
}
(** The event of a cron trigger. *)

(** A batch of messages, which a [queue] handler receives from a queue that
    the Worker consumes.

    The handler {b acknowledges} each message, so that it is not delivered
    again, or {b retries} it, so that it is delivered again later. A
    message that the handler neither acknowledges nor retries is
    acknowledged if the handler succeeds, and retried if it fails. *)
module Queue_batch : sig
  type t
  (** A batch. *)

  type message
  (** A message of a batch, which the handler acknowledges or retries. *)

  val queue : t -> string
  (** The name of the queue that the batch comes from. *)

  val messages : t -> message list
  (** The messages of the batch. *)

  val message : message -> Cloudflare_queues.message
  (** [message m] is the content of [m]: its id, when it was sent, how many
      times it has been delivered, and its body. *)

  val ack : message -> unit
  (** Acknowledges the message: it is not delivered again, even if the
      handler fails afterwards. *)

  val retry : ?delay_seconds:int -> message -> unit
  (** Asks for the message to be delivered again, after [delay_seconds]
      seconds if given. *)

  val ack_all : t -> unit
  (** Acknowledges every message of the batch. *)

  val retry_all : ?delay_seconds:int -> t -> unit
  (** Retries every message of the batch. *)
end

(** {1 The Cache API} *)

(** Responses kept in the Cloudflare data centre that runs the Worker,
    keyed by the request's URL. Only [GET] requests can be cached, and each
    data centre has its own cache.

    This handler serves a page from the cache, and fetches it on a miss:
    {[
      let cached_fetch req _env _ctx =
        let open Lwt.Syntax in
        let module W = Cloudflare_worker in
        let cache = W.Cache.default () in
        let* hit = W.Cache.match_ cache req in
        match hit with
        | Some response -> Lwt.return response
        | None ->
            let* response = W.fetch (W.Request.make "https://example.com/") in
            let+ () = W.Cache.put cache req (W.Response.clone response) in
            response
    ]}

    Cloudflare's
    {{:https://developers.cloudflare.com/workers/runtime-apis/cache/}Cache
    API documentation} lists the responses it declines to store. *)
module Cache : sig
  type t
  (** A cache. *)

  val default : unit -> t
  (** The default cache, which {!val-fetch} also uses. *)

  val open_ : string -> t Lwt.t
  (** [open_ name] is the cache named [name], separate from the default
      one. *)

  val match_ : ?ignore_method:bool -> t -> request -> response option Lwt.t
  (** [match_ cache req] is the response cached for [req], or [None]. With
      [~ignore_method:true], [req] is looked up as if it were a [GET]
      request. *)

  val put : t -> request -> response -> unit Lwt.t
  (** [put cache req resp] stores [resp] for [req]. The response's
      [Cache-Control] header says how long it is kept. [put] reads the body
      of [resp], which can then no longer be sent: store a
      {!Response.clone} and send the original. The promise fails with
      [Cloudflare_lwt.Error] when [req] is not a [GET] request. *)

  val delete : ?ignore_method:bool -> t -> request -> bool Lwt.t
  (** [delete cache req] removes the response cached for [req], and is
      [true] if there was one. [ignore_method] is as for {!match_}. *)
end

(** {1 Registering handlers} *)

(** Entry points other than {!run}'s handlers, for libraries.
    [Cloudflare_durable_object] registers its classes here,
    [Cloudflare_workflow] its Workflows, and [Cloudflare_email] and
    [Cloudflare_tail] their handlers. A Worker has no need for it. *)
module Exports : sig
  val add : string -> string -> Js_of_ocaml.Js.Unsafe.any -> unit
  (** [add kind name v] hands [v] to the JavaScript entry point, which
      finds it as [handlers[kind][name]] once {!run} is called. With the
      kind ["extraHandlers"], [v] is the Worker's [email] or [tail]
      handler, called with the event, the environment and the context.
      Raises [Invalid_argument] after {!run}. *)

  val ctx_of_any : Js_of_ocaml.Js.Unsafe.any -> ctx
  (** [ctx_of_any v] is the JavaScript execution context [v]. *)
end

val run :
  ?fetch:(request -> env -> ctx -> response Lwt.t) ->
  ?methods:(env * ctx) Cloudflare_rpc.handler list ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit Lwt.t) ->
  ?queue:(Queue_batch.t -> env -> ctx -> unit Lwt.t) ->
  unit ->
  unit
(** [run ()] registers the Worker's handlers. Call it once, at the end of
    the program's initialisation: the Worker fails to start if it is not
    called, and a second call raises [Invalid_argument]. Libraries such as
    [Cloudflare_durable_object] register their own entry points before
    that.

    - [fetch] answers HTTP requests. When an exception escapes it, the
      exception is logged and the client gets a 500.
    - [methods] are the Worker's RPC methods, which other Workers call
      through a service binding with {!Service.call}. Each method gets the
      environment and the context, then its argument.
    - [scheduled] runs on cron triggers.
    - [queue] consumes batches of queue messages.

    When an exception escapes [scheduled] or [queue], it is logged and the
    invocation fails, so the messages of a queue batch that are neither
    acknowledged nor retried are delivered again. *)

(** {1 Storage and service bindings}

    KV, R2, D1, queue producers and Workers AI, through the Worker's
    bindings. Each module implements an interface of [cloudflare-services],
    such as [Cloudflare_kv.S], which [Cloudflare_kv_lwt] also implements
    over the REST API, so that code written against the
    interface runs both in a Worker and natively.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    describes them. A binding comes from the environment by name, as in
    [Cloudflare_worker.Kv.of_env env "MY_KV"]. *)

module Kv = Kv
(** Workers KV, a key-value store. *)

module R2 = R2
(** R2, an object store. *)

module D1 = D1
(** D1, an SQL database. *)

module Queues = Queues
(** Sending messages to a queue. *)

module Ai = Ai
(** Workers AI, to run AI models. *)

(** {1 Other bindings} *)

module Service = Service
(** Calls to other Workers, through service bindings. *)

module Rate_limit = Rate_limit
(** Rate limiting. *)

module Analytics_engine = Analytics_engine
(** Writing data points to Workers Analytics Engine. *)
