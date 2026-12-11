(** Cloudflare Workers in direct style, with Eio.

    With this library, a Worker's handlers are plain functions that
    return their results, rather than Lwt promises. They run in Eio
    fibers, which {{:https://github.com/ocaml-multicore/eio_js}eio_js}
    schedules on JavaScript's event loop. The modules here are those of
    [Cloudflare_worker], with the same types, but their functions wait for
    their results instead of returning promises.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/workers_eio.html}Workers
    with Eio} shows how to use them, and
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/workers.html}Writing
    Workers} explains the concepts.

    This Worker serves the values of the KV namespace bound as [KV]:
    {[
      module W = Cloudflare_worker_eio

      let () =
        W.run
          ~fetch:(fun req env _ctx ->
            match W.Kv.get (W.Kv.of_env env "KV") (W.Request.path req) with
            | Some v -> W.Response.text v
            | None -> W.Response.text ~status:404 "not found")
          ()
    ]}

    Compile such Workers with [--effects=cps], or with
    [--effects=double-translation] where the compiler accepts it.
    [--effects=jspi] cannot work, since eio_js resumes fibers from
    JavaScript callbacks.

    {b Fibers and requests.} Each event, such as a request, runs in a
    group of fibers of its own, and Eio's functions, such as
    [Eio.Fiber.both], work inside it. The Workers runtime ties each I/O
    operation to the request that performs it. A fiber is always resumed
    in its own request's context, even when another request wakes it up,
    for instance by resolving an [Eio.Promise], so its I/O is still done
    on behalf of its own request. Waiting does not keep a request alive,
    though: the runtime cancels a request that has no I/O of its own
    pending.

    The functions that wait must be called from a fiber, that is, from a
    handler. Outside one, during initialisation for instance, waiting
    raises [Effect.Unhandled].

    The service modules, {!Kv}, {!R2}, {!D1}, {!Queues} and {!Ai},
    implement the interfaces of [cloudflare-services], such as
    {!Cloudflare_kv.module-type-S}, with {!Io} in direct style, so code
    written against those interfaces runs with them. Their types are
    those of the Lwt bindings: [Kv.t] is [Cloudflare_worker.Kv.t], so the
    [Env] modules that [cloudflare-gen-env] generates work with them.

    A call that fails raises {!Cloudflare_runtime.Error}. The other
    libraries of the direct style are [Cloudflare_durable_object_eio], for
    Durable Objects, [Cloudflare_worker_eio_flow], for Eio flows, and
    [Cloudflare_worker_eio_bindings], for the other bindings. *)

open Cloudflare_worker

module Io : Cloudflare_runtime.IO with type 'a t = 'a
(** Direct style: [Io.bind x f] is [f x]. [Io.catch] does not catch
    [Eio.Cancel.Cancelled], so that cancellation goes through. *)

(** {1 Handlers} *)

val run :
  ?fetch:(request -> env -> ctx -> response) ->
  ?methods:(env * ctx) Cloudflare_rpc.handler list ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit) ->
  ?queue:(Queue_batch.t -> env -> ctx -> unit) ->
  unit ->
  unit
(** [run ~fetch ()] registers the Worker's handlers, as
    {!Cloudflare_worker.run} does, with handlers in direct style. Each
    event runs in a new group of fibers. [methods] are the Worker's RPC
    methods, made with {!Rpc.implement}. Call [run] once, at the end of
    initialisation. *)

val wait_until : ctx -> (unit -> unit) -> unit
(** [wait_until ctx f] runs [f] in a new group of fibers, which the Worker
    keeps running after the response is sent. *)

val fetch : request -> response
(** [fetch req] sends the request [req] and waits for its response, as
    {!Cloudflare_worker.fetch} does. An HTTP error status is a response,
    and a network failure raises [Cloudflare_runtime.Error (Runtime msg)]. *)

(** {1 Promises}

    Between direct style, Lwt and JavaScript. *)

val await : 'a Js_of_ocaml.Promise.t -> 'a
(** [await p] waits for the JavaScript promise [p] and returns its value.
    A rejection raises [Js_of_ocaml_eio.Eio_promise.Rejected]. *)

val await_lwt : 'a Lwt.t -> 'a
(** [await_lwt p] waits for the Lwt promise [p] and returns its value, or
    raises its exception. It calls Lwt code from direct-style code. *)

val to_lwt : (unit -> 'a) -> 'a Lwt.t
(** [to_lwt f] runs [f] in a new group of fibers, and is a promise of its
    result, which fails with [f]'s exception if [f] raises one. It gives
    direct-style code to an Lwt function. *)

(** {1 Requests, responses and streams} *)

(** Requests, as in {!Cloudflare_worker.Request}, whose body is read in
    direct style. *)
module Request : sig
  type t = request
  (** A request: a JavaScript [Request] object. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The JavaScript object. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** A JavaScript [Request] object, as a request. *)

  val make :
    ?meth:string ->
    ?headers:(string * string) list ->
    ?body:string ->
    string ->
    request
  (** [make url] is a request for [url], by default a [GET], to send with
      {!val-fetch} or to a Durable Object. *)

  val url : request -> string
  (** The request's URL. *)

  val meth : request -> string
  (** The request's method, such as ["GET"]. *)

  val path : request -> string
  (** The path of the request's URL. *)

  val query : request -> string -> string option
  (** [query req name] is the value of the query parameter [name] of the
      request's URL, or the first one if there are several. *)

  val header : request -> string -> string option
  (** [header req name] is the value of the header [name], in any case. *)

  val body : request -> string
  (** Waits for the request's body, and returns its bytes. *)

  val body_stream : request -> Cloudflare_stream.t option
  (** The request's body as a stream, or [None] if it has none. *)

  val json : 'a Jsont.t -> request -> 'a
  (** [json codec req] waits for the request's body, and decodes it from
      JSON with [codec]. A body that does not decode raises
      [Cloudflare_runtime.Error (Runtime msg)], as
      {!Cloudflare_worker.Request.json} explains. *)
end

(** Responses, as in {!Cloudflare_worker.Response}, whose body is read in
    direct style. *)
module Response : sig
  type t = response
  (** A response: a JavaScript [Response] object. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The JavaScript object. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** A JavaScript [Response] object, as a response. *)

  val make :
    ?status:int -> ?headers:(string * string) list -> string -> response
  (** [make body] is a response whose body is the bytes [body], by default
      with status 200. *)

  val text :
    ?status:int -> ?headers:(string * string) list -> string -> response
  (** [text s] is a response whose body is the text [s], with
      [Content-Type: text/plain; charset=utf-8]. *)

  val json :
    ?status:int ->
    ?headers:(string * string) list ->
    'a Jsont.t ->
    'a ->
    response
  (** [json codec v] is a response whose body is [v], encoded as JSON with
      [codec]. *)

  val stream :
    ?status:int ->
    ?headers:(string * string) list ->
    Cloudflare_stream.t ->
    response
  (** [stream s] is a response whose body is sent as it is read from [s],
      without being held in memory. *)

  val websocket :
    ?headers:(string * string) list -> Cloudflare_worker.Websocket.t -> response
  (** [websocket client] is the [101 Switching Protocols] response that
      hands the client end of a {!Websocket.pair} to the client. *)

  val clone : response -> response
  (** A copy of the response. A body can be read only once: to both
      cache and send a response, cache a copy. *)

  val status : response -> int
  (** The response's status. *)

  val header : response -> string -> string option
  (** [header resp name] is the value of the header [name], in any case. *)

  val body : response -> string
  (** Waits for the response's body, and returns its bytes. *)

  val body_stream : response -> Cloudflare_stream.t option
  (** The response's body as a stream, or [None] if it has none. *)
end

(** JavaScript streams of bytes, [Cloudflare_stream.t], read and made in
    direct style. [Cloudflare_worker_eio_flow] turns them into Eio
    flows. *)
module Stream : sig
  type t = Cloudflare_stream.t
  (** A JavaScript [ReadableStream] of bytes. *)

  val reader : t -> unit -> string option
  (** [reader s] locks [s] for reading, and returns a function that waits
      for the next chunk of [s], or returns [None] at the end. The lock is
      released at the end of the stream, or when a read fails. *)

  val iter : (string -> unit) -> t -> unit
  (** [iter f s] reads [s] to the end, and calls [f] on each chunk, in
      order. *)

  val fold : ('acc -> string -> 'acc) -> 'acc -> t -> 'acc
  (** [fold f init s] reads [s] to the end, and combines its chunks with
      [f], in order. *)

  val to_string : t -> string
  (** [to_string s] reads [s] to the end, and returns its whole content. *)

  val of_chunks : (unit -> string option) -> t
  (** [of_chunks next] is a stream whose chunks [next ()] produces, until
      it returns [None]. Each call runs in a new group of fibers, when the
      reader of the stream wants more. If [next] raises an exception, the
      stream fails with it. *)
end

(** WebSockets, as in {!Cloudflare_worker.Websocket}, with event handlers
    in direct style. *)
module Websocket : sig
  type t = Cloudflare_worker.Websocket.t
  (** One end of a WebSocket connection. *)

  type message = Cloudflare_worker.Websocket.message =
    | Text of string
    | Binary of string  (** A message, of text or of bytes. *)

  type ready_state = Cloudflare_worker.Websocket.ready_state =
    | Connecting
    | Open
    | Closing
    | Closed  (** The state of a connection. *)

  type close_event = Cloudflare_worker.Websocket.close_event = {
    code : int;
    reason : string;
    was_clean : bool;
  }
  (** How a connection was closed: the close code and reason that the
      other end sent, and whether the closing handshake completed. *)

  val pair : unit -> t * t
  (** [pair ()] is a new connection, as [(client, server)]: hand [client]
      to the client with {!Response.websocket}, and use [server]. *)

  val accept : t -> unit
  (** [accept ws] starts delivering the events of [ws] to its handlers.
      A Durable Object accepts its hibernatable WebSockets with
      [Cloudflare_durable_object_eio.State.accept_websocket] instead. *)

  val send : t -> message -> unit
  (** [send ws m] sends the message [m]. Raises {!Cloudflare_runtime.Error}
      if the connection is not open. *)

  val send_json : t -> 'a Jsont.t -> 'a -> unit
  (** [send_json ws codec v] sends [v], encoded as JSON with [codec], as a
      text message. *)

  val json : 'a Jsont.t -> message -> 'a
  (** [json codec m] decodes the message [m] from JSON with [codec].
      Raises [Cloudflare_runtime.Error (Runtime msg)] if it does not
      decode. *)

  val close : ?code:int -> ?reason:string -> t -> unit
  (** [close ws] closes the connection, with the close [code] and
      [reason] given. *)

  val ready_state : t -> ready_state
  (** The state of the connection. *)

  val on_message : t -> (message -> unit) -> unit
  (** [on_message ws f] calls [f] on each message that [ws] receives. Each
      call runs in a new group of fibers, one at a time, in order, and an
      exception that escapes [f] is logged. *)

  val on_close : t -> (close_event -> unit) -> unit
  (** [on_close ws f] calls [f] when the connection closes, as
      {!on_message} calls its function. *)

  val on_error : t -> (string -> unit) -> unit
  (** [on_error ws f] calls [f] with the message of each error of the
      connection, as {!on_message} calls its function. *)

  val set_attachment : t -> 'a Jsont.t -> 'a -> unit
  (** [set_attachment ws codec v] keeps the small value [v], encoded with
      [codec], with the connection. In a Durable Object, it survives the
      object's hibernation, unlike the object's OCaml values. *)

  val attachment : t -> 'a Jsont.t -> 'a option
  (** [attachment ws codec] is the value that {!set_attachment} kept, or
      [None]. *)

  val of_response : response -> t option
  (** [of_response resp] is the client end of the connection of a [101]
      response, not accepted yet, or [None] for another response. *)

  val connect :
    ?headers:(string * string) list ->
    ?fetch:(request -> response) ->
    string ->
    t
  (** [connect url] sends a request with [Upgrade: websocket] to [url],
      with the extra [headers], and returns the accepted connection. The
      request goes through [fetch], by default {!val-fetch}, such as a
      Durable Object's [Stub.fetch]. Raises {!Cloudflare_runtime.Error}
      if the server does not upgrade the connection. *)
end

(** The Cache API, as in {!Cloudflare_worker.Cache}, in direct style: a
    cache of responses in the data centre, keyed by request URL, for [GET]
    requests. *)
module Cache : sig
  type t = Cloudflare_worker.Cache.t
  (** A cache. *)

  val default : unit -> t
  (** The zone's cache, which [fetch] shares. *)

  val open_ : string -> t
  (** [open_ name] is the cache named [name], of its own. *)

  val match_ : ?ignore_method:bool -> t -> request -> response option
  (** [match_ cache req] is the response cached for [req], if any. With
      [~ignore_method:true], the request's method does not matter. *)

  val put : t -> request -> response -> unit
  (** [put cache req resp] caches [resp] for [req], as its
      [Cache-Control] headers allow. It reads the body of [resp], so cache
      a {!Response.clone} of a response that you also send. *)

  val delete : ?ignore_method:bool -> t -> request -> bool
  (** [delete cache req] removes the response cached for [req], and says
      whether there was one. *)
end

(** {1 TCP sockets} *)

(** Outgoing TCP connections, as in {!Cloudflare_socket}, which describes
    how they behave, in direct style. [Cloudflare_worker_eio_flow] turns
    them into Eio flows. *)
module Socket : sig
  type t = Cloudflare_socket.t
  (** A connection. *)

  type secure_transport = Cloudflare_socket.secure_transport
  (** Plain TCP, TLS from the start, or plain TCP upgraded later with
      {!start_tls}. *)

  type info = Cloudflare_socket.info = {
    remote_address : string option;
    local_address : string option;
  }
  (** The addresses of the two ends of a connection, when the runtime
      gives them. *)

  val connect :
    ?secure_transport:secure_transport -> ?allow_half_open:bool -> string -> t
  (** [connect "host:port"] opens a connection, as
      {!Cloudflare_socket.connect} does. It returns at once: a connection
      that cannot be established makes {!opened} raise. *)

  val connect_to :
    ?secure_transport:secure_transport ->
    ?allow_half_open:bool ->
    hostname:string ->
    port:int ->
    unit ->
    t
  (** {!connect}, with the host name and the port apart. *)

  val opened : t -> info
  (** [opened s] waits until the connection is established, and its TLS
      handshake done if any. Raises {!Cloudflare_runtime.Error} if it
      cannot be established. *)

  val closed : t -> unit
  (** [closed s] waits until the connection is closed. Raises
      {!Cloudflare_runtime.Error} if the connection fails. *)

  val secure_transport : t -> secure_transport
  (** How the connection was opened. *)

  val upgraded : t -> bool
  (** Whether {!start_tls} has upgraded the connection, which can then no
      longer be used. *)

  val read : t -> string option
  (** [read s] waits for the next bytes that arrive, or returns [None] once
      the other end has closed its side. *)

  val read_all : t -> string
  (** [read_all s] reads until the other end closes its side, and returns
      what arrived. *)

  val readable : t -> Stream.t
  (** The incoming bytes as a stream, to send as a response body for
      instance. Once it is read from, {!read} cannot be used. *)

  val write : t -> string -> unit
  (** [write s bytes] waits until [bytes] are handed to the network. *)

  val close_write : t -> unit
  (** [close_write s] closes this side of the connection once the pending
      writes are sent. The other end can still send data. *)

  val close : t -> unit
  (** [close s] closes both sides of the connection at once. *)

  val start_tls : ?expected_server_hostname:string -> t -> t
  (** [start_tls s] upgrades the connection [s], opened with
      [`Starttls], to TLS, and returns the new connection, as
      {!Cloudflare_socket.start_tls} does. *)

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  (** The runtime's [Socket] object. *)

  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  (** A [Socket] object, from a JavaScript library for instance. *)
end

(** {1 RPC and service bindings} *)

(** Workers RPC, as in {!Cloudflare_rpc}, with methods implemented and
    called in direct style. *)
module Rpc : sig
  module Method = Cloudflare_rpc.Method
  (** Methods, described once for their callers and their
      implementation. *)

  val implement :
    ('a, 'b) Method.t -> ('ctx -> 'a -> 'b) -> 'ctx Cloudflare_rpc.handler
  (** [implement m f] implements the method [m] with [f]. Each call runs
      in a new group of fibers. *)

  val implement_js :
    string ->
    ('ctx -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any) ->
    'ctx Cloudflare_rpc.handler
  (** [implement_js name f] implements the method [name], whose arguments
      and result are JavaScript values. *)

  val call : Js_of_ocaml.Js.Unsafe.any -> ('a, 'b) Method.t -> 'a -> 'b
  (** [call target m arg] calls the method [m] of [target] and waits for
      its result. A failure of the method raises
      [Cloudflare_runtime.Error (Runtime msg)]. *)

  val call_js :
    Js_of_ocaml.Js.Unsafe.any ->
    string ->
    Js_of_ocaml.Js.Unsafe.any array ->
    Js_of_ocaml.Js.Unsafe.any
  (** [call_js target name args] calls the method [name] of [target], with
      JavaScript arguments and result. *)
end

(** Service bindings, as in {!Cloudflare_worker.Service}, in direct
    style: calls to another Worker. *)
module Service : sig
  type t = Cloudflare_worker.Service.t
  (** A service binding. *)

  val of_env : env -> string -> t
  (** [of_env env name] is the service binding named [name]. *)

  val fetch : t -> request -> response
  (** [fetch svc req] sends [req] to the other Worker's [fetch] handler,
      and waits for its response. *)

  val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b
  (** [call svc m arg] calls the RPC method [m] of the other Worker. A
      failure of the method raises [Cloudflare_runtime.Error (Runtime
      msg)]. *)

  val call_js :
    t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
  (** [call_js svc name args] calls the method [name], with JavaScript
      arguments and result. *)
end

(** {1 Services through bindings}

    KV, R2, D1, Queues and Workers AI through the Worker's bindings, as
    [Cloudflare_worker] has them, in direct style. *)

(** Workers KV through a KV binding. *)
module Kv : sig
  include
    Cloudflare_kv.Ext with module Io = Io and type t = Cloudflare_worker.Kv.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  (** [of_env env name] is the KV namespace bound as [name]. *)
end

(** R2 through a bucket binding, with everything that
    {!Cloudflare_worker.R2} can do. *)
module R2 : sig
  include
    Cloudflare_r2.S with module Io = Io and type t = Cloudflare_worker.R2.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  (** [of_env env name] is the bucket bound as [name]. *)

  val put_with_metadata :
    ?content_type:string ->
    custom_metadata:(string * string) list ->
    t ->
    string ->
    string ->
    unit
  (** [put_with_metadata ~custom_metadata bucket key content] is {!put},
      with custom metadata: names and values that R2 keeps with the
      object. *)

  val custom_metadata : t -> string -> (string * string) list option
  (** [custom_metadata bucket key] is the custom metadata of the object
      [key], or [None] if there is no such object. *)

  val get_stream : t -> string -> (Cloudflare_r2.info * Stream.t) option
  (** [get_stream bucket key] is the object [key], with its content as a
      stream, which a response can send as it is, or [None] if there is no
      such object. *)

  val put_stream :
    ?content_type:string -> ?length:float -> t -> string -> Stream.t -> unit
  (** [put_stream bucket key s] stores the object [key], whose content is
      read from [s]. R2 needs the length of the content: give [length]
      for a stream that does not know it, as
      {!Cloudflare_worker.R2.put_stream} explains. *)

  (** {2 Beyond the interface}

      The object details, ranged and conditional reads, writes with
      options, and multipart uploads of {!Cloudflare_worker.R2}, which
      describes them, in direct style. *)

  type checksums = Cloudflare_worker.R2.checksums = {
    md5 : string option;
    sha1 : string option;
    sha256 : string option;
    sha384 : string option;
    sha512 : string option;
  }
  (** The checksums of an object, in hexadecimal, as in
      {!Cloudflare_worker.R2.type-checksums}. *)

  type http_metadata = Cloudflare_worker.R2.http_metadata = {
    content_type : string option;
    content_language : string option;
    content_disposition : string option;
    content_encoding : string option;
    cache_control : string option;
    cache_expiry : float option;
  }
  (** The HTTP headers stored with an object, as in
      {!Cloudflare_worker.R2.type-http_metadata}. *)

  val http_metadata :
    ?content_type:string ->
    ?content_language:string ->
    ?content_disposition:string ->
    ?content_encoding:string ->
    ?cache_control:string ->
    ?cache_expiry:float ->
    unit ->
    http_metadata
  (** [http_metadata ()] is the HTTP metadata with the values given. *)

  type range = Cloudflare_worker.R2.range =
    | Bytes of { offset : float; length : float option }
    | Suffix of float
        (** A range of bytes to read, as in {!Cloudflare_worker.R2.type-range}:
      from an offset, or at the end. *)

  type object_info = Cloudflare_worker.R2.object_info = {
    key : string;
    version : string;
    size : float;
    etag : string;
    http_etag : string;
    uploaded : float;
    storage_class : string;
    checksums : checksums;
    http_metadata : http_metadata;
    custom_metadata : (string * string) list;
    range : range option;
  }
  (** Everything R2 knows of an object, as in
      {!Cloudflare_worker.R2.type-object_info}. *)

  val to_info : object_info -> Cloudflare_r2.info
  (** The part of an {!type-object_info} that the interface knows. *)

  val head_object : t -> string -> object_info option
  (** [head_object bucket key] is everything R2 knows of the object [key],
      or [None] if there is no such object. *)

  type conditional = Cloudflare_worker.R2.conditional
  (** A condition on the stored object, on its etag or its upload time. *)

  val conditional :
    ?etag_matches:string ->
    ?etag_does_not_match:string ->
    ?uploaded_before:float ->
    ?uploaded_after:float ->
    ?seconds_granularity:bool ->
    unit ->
    conditional
  (** [conditional ()] is the condition that the values given all hold,
      as {!Cloudflare_worker.R2.val-conditional} explains. *)

  type 'body read = 'body Cloudflare_worker.R2.read =
    | Body of object_info * 'body
    | Precondition_failed of object_info
    | Missing
        (** The result of a ranged or conditional read: the object and its
      content; the object only, when the condition does not hold; or
      nothing, when there is no such object. *)

  val get_object :
    ?range:range -> ?only_if:conditional -> t -> string -> string read
  (** [get_object bucket key] reads the object [key], or its [range], if
      it exists and [only_if] holds. *)

  val get_object_stream :
    ?range:range -> ?only_if:conditional -> t -> string -> Stream.t read
  (** {!get_object}, with the content as a stream. *)

  type checksum = Cloudflare_worker.R2.checksum =
    | Md5 of string
    | Sha1 of string
    | Sha256 of string
    | Sha384 of string
    | Sha512 of string
        (** The expected checksum of the content of a put, in hexadecimal. *)

  val put_object :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?checksum:checksum ->
    ?storage_class:string ->
    ?only_if:conditional ->
    t ->
    string ->
    string ->
    object_info option
  (** [put_object bucket key content] stores the object [key] with the
      options given, and returns what R2 stored, or [None], storing
      nothing, if [only_if] does not hold. *)

  val put_object_stream :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?checksum:checksum ->
    ?storage_class:string ->
    ?only_if:conditional ->
    ?length:float ->
    t ->
    string ->
    Stream.t ->
    object_info option
  (** {!put_object}, with the content read from a stream, whose [length]
      is as for {!put_stream}. *)

  (** Uploads of large objects in parts, as in
      {!Cloudflare_worker.R2.Multipart}. *)
  module Multipart : sig
    type upload = Cloudflare_worker.R2.Multipart.upload
    (** An upload in progress. *)

    type part = Cloudflare_worker.R2.Multipart.part = {
      part_number : int;
      etag : string;
    }
    (** An uploaded part, to give to {!complete}. *)

    val create :
      ?http_metadata:http_metadata ->
      ?custom_metadata:(string * string) list ->
      ?storage_class:string ->
      t ->
      string ->
      upload
    (** [create bucket key] starts uploading the object [key]. *)

    val resume : t -> string -> string -> upload
    (** [resume bucket key upload_id] is the upload of [key] that
        {!create} started with the identifier [upload_id], from another
        request for instance. *)

    val key : upload -> string
    (** The key of the object being uploaded. *)

    val upload_id : upload -> string
    (** The upload's identifier, for {!resume}. *)

    val upload_part : upload -> int -> string -> part
    (** [upload_part u n bytes] uploads [bytes] as the part number [n],
        from 1. *)

    val upload_part_stream : ?length:float -> upload -> int -> Stream.t -> part
    (** {!upload_part}, with the part read from a stream, whose [length]
        is as for {!put_stream}. *)

    val complete : upload -> part list -> object_info
    (** [complete u parts] assembles the parts into the object, in the
        order of their numbers. *)

    val abort : upload -> unit
    (** [abort u] discards the upload and its parts. *)
  end
end

(** D1 through a database binding. *)
module D1 : sig
  include
    Cloudflare_d1.S with module Io = Io and type t = Cloudflare_worker.D1.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  (** [of_env env name] is the database bound as [name]. *)
end

(** Queues through a producer binding. *)
module Queues : sig
  include
    Cloudflare_queues.Producer_ext
      with module Io = Io
       and type t = Cloudflare_worker.Queues.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  (** [of_env env name] is the queue bound as [name]. *)

  val send_bytes : ?delay_seconds:int -> t -> string -> unit
  (** [send_bytes queue bytes] sends a message of raw bytes, which the
      REST API cannot send. *)
end

(** Workers AI through an AI binding. *)
module Ai : sig
  include
    Cloudflare_ai.S with module Io = Io and type t = Cloudflare_worker.Ai.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  (** [of_env env name] is the AI binding named [name]. *)

  val stream_text :
    t ->
    string ->
    Cloudflare_ai.Text_generation.input ->
    (unit -> string option) * (unit -> unit)
  (** [stream_text ai name input] runs the text generation model [name] on
      [input], and returns two functions. The first waits for the next
      piece of the text, as the model produces it, or returns [None] at
      the end. The second stops the model's stream, to give up early. *)
end

(** {1 The REST API, from a Worker}

    These modules send requests to Cloudflare's REST API with
    [Cloudflare_lwt], over [fetch], through [openapi-lwt-js], which
    [cloudflare-worker] links. They take a [Cloudflare_lwt.Client.t], such as
    [Cloudflare_lwt.Client.from_env ~getenv:(Cloudflare_worker.var env) ()],
    which reads the credentials from the Worker's variables and
    secrets. *)

(** [Cloudflare_lwt]'s runner in direct style, for code written over any
    runner, such as [Cloudflare_services_rest.Kv.Make]. *)
module Runner :
  Cloudflare_runtime.RUNNER
    with module Io = Io
     and type client = Cloudflare_lwt.Client.t

val run_op : Cloudflare_lwt.Client.t -> 'a Cloudflare_runtime.op -> 'a
(** [run_op client op] sends the operation [op] of the generated REST
    API, such as one of [Cloudflare_api_zones], and waits for its result.
    Raises {!Cloudflare_runtime.Error} if it fails. *)

(** The services over the REST API, as [Cloudflare_kv_lwt] and the
    others have them, in direct style. *)
module Rest : sig
  (** Workers KV. *)
  module Kv : sig
    include
      Cloudflare_services_rest.Kv.S
        with module Io = Io
         and type client := Cloudflare_lwt.Client.t
  end

  (** R2 object storage. *)
  module R2 : sig
    include
      Cloudflare_services_rest.R2.S
        with module Io = Io
         and type client := Cloudflare_lwt.Client.t

    val get_stream : t -> string -> (Cloudflare_r2.info * Stream.t) option
    (** [get_stream bucket key] is the object [key], with its content as a
        stream, read as it arrives, or [None] if there is no such object.
        A response can send the stream as it is, and cancelling the stream
        stops the transfer. *)

    val put_stream :
      ?content_type:string -> ?length:int -> t -> string -> Stream.t -> unit
    (** [put_stream bucket key s] stores the object [key], whose content is
        read from [s], such as a request's body, without holding it in
        memory. Give its [length] in bytes when you know it, to send it as
        the [Content-Length]. *)
  end

  (** D1 databases. *)
  module D1 : sig
    include
      Cloudflare_services_rest.D1.S
        with module Io = Io
         and type client := Cloudflare_lwt.Client.t
  end

  (** Queues: sending messages, and pulling them. *)
  module Queues : sig
    include
      Cloudflare_services_rest.Queues.S
        with module Io = Io
         and type client := Cloudflare_lwt.Client.t
  end

  (** Workers AI. *)
  module Ai : sig
    include
      Cloudflare_services_rest.Ai.S
        with module Io = Io
         and type client := Cloudflare_lwt.Client.t

    val stream_text :
      t ->
      string ->
      Cloudflare_ai.Text_generation.input ->
      (unit -> string option) * (unit -> unit)
    (** [stream_text ai name input] is like
        {!Cloudflare_worker_eio.Ai.stream_text}, over the REST API: the
        second function stops the transfer. *)
  end
end
