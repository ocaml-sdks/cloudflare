(** Durable Objects: calling them from a Worker, and implementing them in
    OCaml.

    A {b Durable Object} is an instance of a class, identified by a name or
    an id, with its own storage. Cloudflare runs each object in a single
    place, and while the object reads or writes its storage, no other call
    reaches it. An object can therefore hold state that many requests
    share, consistently. A caller gets a {b stub} for an object from the
    class's {b namespace}, then calls the object's methods with
    {!Stub.call} or sends it requests with {!Stub.fetch}.

    This counter keeps one count per name, and no increment is lost:
    {[
      module D = Cloudflare_durable_object

      let increment = D.Method.v "increment" Jsont.int Jsont.int

      let () =
        D.define "Counter" (fun state _env ->
            let storage = D.State.storage state in
            D.instance
              ~methods:
                [ D.implement increment (fun by ->
                      let open Lwt.Syntax in
                      let* n = D.Storage.get storage Jsont.int "count" in
                      let n = Option.value n ~default:0 + by in
                      let+ () = D.Storage.put storage Jsont.int "count" n in
                      n) ]
              ())

      let count req env _ctx =
        let open Lwt.Syntax in
        let counters = D.Namespace.of_env env "COUNTER" in
        let counter = D.Namespace.get_by_name counters (Cloudflare_worker.Request.path req) in
        let+ n = D.Stub.call counter increment 1 in
        Cloudflare_worker.Response.text (string_of_int n)
    ]}

    The method [increment] is described once, and serves both the
    implementation and the callers. The wrangler configuration must also
    declare the class, with a binding for its namespace and a migration
    that creates it, and the bundle must export it:
    [worker-bundle --durable-object Counter]. A class can be called from
    the Worker that defines it, or from other Workers.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/durable_objects.html}RPC,
    Durable Objects, Workflows and Containers} has the configuration and
    more examples.

    When a call to an object or to the runtime fails, for instance because
    of an exception inside the object, the promise fails with
    [Cloudflare_lwt.Error (Runtime msg)]. *)

(** {1 Calling Durable Objects} *)

(** Object ids. *)
module Id : sig
  type t
  (** The id of an object. *)

  val to_string : t -> string
  (** The id as 64 hexadecimal digits, which {!Namespace.id_from_string}
      turns back into an id. *)

  val name : t -> string option
  (** The name that the id was made from, by {!Namespace.id_from_name},
      when it is known. *)

  val equal : t -> t -> bool
  (** Whether two ids are the same. *)
end

type stub
(** A {b stub}: the means to call one object. *)

(** The objects of a class. *)
module Namespace : sig
  type t
  (** A namespace: all the objects of a class, as a [durable_objects]
      binding of the Worker gives them. *)

  val of_env : Cloudflare_worker.env -> string -> t
  (** [of_env env "COUNTER"] is the namespace bound as [COUNTER] in the
      Worker's environment. Nothing is checked until the first call. *)

  val id_from_name : t -> string -> Id.t
  (** [id_from_name ns name] is the id of the object called [name]: the
      same name always gives the same object. *)

  val id_from_string : t -> string -> Id.t
  (** [id_from_string ns s] is the id that {!Id.to_string} turned into
      [s]. Raises [Cloudflare_lwt.Error] if [s] is not an id of this
      namespace. *)

  val new_unique_id : ?jurisdiction:string -> t -> Id.t
  (** A new id, for an object that has no name. [jurisdiction], such as
      ["eu"], keeps the object and its data within a region. *)

  val get : ?location_hint:string -> t -> Id.t -> stub
  (** [get ns id] is a stub for the object [id], which is created on first
      use. [location_hint], such as ["weur"] for Western Europe, asks for
      a new object to be placed near that region. *)

  val get_by_name : ?location_hint:string -> t -> string -> stub
  (** [get_by_name ns name] is a stub for the object called [name], as
      [get ns (id_from_name ns name)]. *)
end

module Method = Cloudflare_rpc.Method
(** RPC methods, described once and shared by the callers and the
    implementation. *)

(** Calls to an object. *)
module Stub : sig
  type t = stub
  (** A stub. *)

  val id : t -> Id.t
  (** The object's id. *)

  val name : t -> string option
  (** The object's name, if the stub was made from one. *)

  val fetch : t -> Cloudflare_worker.request -> Cloudflare_worker.response Lwt.t
  (** [fetch stub req] sends [req] to the object's [fetch] handler, and
      returns its response. *)

  val call : t -> ('a, 'b) Method.t -> 'a -> 'b Lwt.t
  (** [call stub m arg] calls the method [m] of the object with [arg]. *)

  val call_js :
    t ->
    string ->
    Js_of_ocaml.Js.Unsafe.any array ->
    Js_of_ocaml.Js.Unsafe.any Lwt.t
  (** [call_js stub name args] calls the method [name] with JavaScript
      arguments, and returns its JavaScript result. It is for objects
      written in JavaScript, or methods whose types jsont cannot
      describe. *)
end

(** {1 Implementing Durable Objects} *)

(** The storage of an object.

    The object's outgoing messages, such as a response or the result of a
    method, wait until the writes made before them are stored durably, so
    that no caller sees a value that could still be lost. While the object
    waits for its storage, no other event reaches it. *)
module Storage : sig
  type t
  (** The storage of an object. *)

  (** {2 Key-value API}

      Values are stored as the JavaScript values of their JSON encoding,
      given by a jsont codec, so that JavaScript code can read them too. *)

  val get : t -> 'a Jsont.t -> string -> 'a option Lwt.t
  (** [get storage codec key] is the value of [key], decoded with [codec],
      or [None] if there is none. The promise fails with
      [Cloudflare_lwt.Error] if the value does not decode. *)

  val put : t -> 'a Jsont.t -> string -> 'a -> unit Lwt.t
  (** [put storage codec key v] stores [v], encoded with [codec], under
      [key]. The promise fails with [Invalid_argument] if [v] cannot be
      encoded. *)

  val delete : t -> string -> bool Lwt.t
  (** [delete storage key] deletes [key], and is [true] if it existed. *)

  val delete_all : t -> unit Lwt.t
  (** Deletes everything the object stores. It deletes the alarm too only
      when the Worker's compatibility date is 2026-02-24 or later. *)

  val list :
    ?prefix:string ->
    ?start:string ->
    ?start_after:string ->
    ?end_:string ->
    ?reverse:bool ->
    ?limit:int ->
    t ->
    'a Jsont.t ->
    (string * 'a) list Lwt.t
  (** [list storage codec] is the keys and values, decoded with [codec], in
      the order of the keys. The keys are those that start with [prefix],
      from [start] included, or from after [start_after], up to [end_]
      excluded, and at most [limit] of them. With [~reverse:true], the
      order is reversed. Without [limit], everything that matches is loaded
      into memory. *)

  (** {2 Alarms}

      An {b alarm} wakes the object up at a given time, by calling the
      [alarm] handler of its {!val-instance}. An object has at most one
      alarm, and a failed alarm handler is retried. Times are in
      milliseconds since the Unix epoch. *)

  val get_alarm : t -> float option Lwt.t
  (** The time of the alarm, or [None] if there is none. *)

  val set_alarm : t -> float -> unit Lwt.t
  (** [set_alarm storage time] sets the alarm, in place of the previous
      one. *)

  val delete_alarm : t -> unit Lwt.t
  (** Removes the alarm. *)

  val sync : t -> unit Lwt.t
  (** Waits until the pending writes are stored durably. *)

  (** {2 SQL}

      Each object of a class declared with [new_sqlite_classes] in its
      migration has an SQLite database. Its calls are synchronous, and
      take parameters as D1's do, for the [?] placeholders of the
      statement. *)

  (** The object's SQL database. *)
  module Sql : sig
    type meta = {
      rows_read : float;  (** How many rows the statement read. *)
      rows_written : float;  (** How many rows the statement wrote. *)
    }
    (** What a statement did. *)

    val exec :
      ?params:Cloudflare_d1.param list -> t -> 'a Jsont.t -> string -> 'a list
    (** [exec storage row sql] runs the SQL [sql] and returns its rows,
        decoded with [row] from a JSON object whose members are the
        columns. With several statements in [sql], the rows are those of
        the last one. Raises [Cloudflare_lwt.Error] on an SQL error, or
        when a row does not decode. Integers are JSON numbers: decode them
        with [Jsont.number] if they may exceed [max_int], which is
        2{^30}-1 under wasm_of_ocaml. *)

    val run : ?params:Cloudflare_d1.param list -> t -> string -> meta
    (** [run storage sql] runs a statement, and ignores its rows. *)

    val database_size : t -> float
    (** The size of the database, in bytes. *)
  end

  val transaction_sync : t -> (unit -> 'a) -> 'a
  (** [transaction_sync storage f] runs [f ()] in a transaction, for its
      {!Sql} calls, and returns its result. If [f] raises, the transaction
      is rolled back and the exception is raised again. Use it rather
      than SQL's [BEGIN TRANSACTION], which {!Sql.exec} refuses. *)
end

(** The state of an object, which {!define}'s function receives. *)
module State : sig
  type t
  (** The state of one object, [ctx] in JavaScript. *)

  val id : t -> Id.t
  (** The object's id. *)

  val storage : t -> Storage.t
  (** The object's storage. *)

  val wait_until : t -> unit Lwt.t -> unit
  (** [wait_until state p] keeps the object running until [p] terminates.
      If [p] fails, its exception is logged. *)

  val container : t -> Cloudflare_worker_bindings.Container.t option
  (** The object's container, for a class that the wrangler configuration
      declares in a [[[containers]]] section, or [None]. The object can
      start the container, reach its ports with
      [Cloudflare_worker_bindings.Container.get_tcp_port], and run commands
      in it with [Cloudflare_worker_bindings.Container.exec]. *)

  val block_concurrency_while : t -> (unit -> 'a Lwt.t) -> 'a Lwt.t
  (** [block_concurrency_while state f] holds back every other event of
      the object until [f ()] terminates, and returns its result. Use it,
      for instance, to load the object's state before it handles its first
      event. *)

  (** {2 WebSockets that hibernate}

      A WebSocket accepted with {!accept_websocket} rather than
      [Cloudflare_worker.Websocket.accept] {b hibernates}: the object can
      leave memory while the connection stays open. The socket's events go
      to the WebSocket handlers of {!val-instance}, of a new instance if
      the object left memory in the meantime. State about a connection
      therefore belongs in the socket's attachment,
      [Cloudflare_worker.Websocket.set_attachment]. *)

  val accept_websocket :
    ?tags:string list -> t -> Cloudflare_worker.Websocket.t -> unit
  (** [accept_websocket state ws] accepts [ws] for hibernation. [tags], at
      most 10 of them, label the socket for {!websockets}. *)

  val websockets : ?tag:string -> t -> Cloudflare_worker.Websocket.t list
  (** The open sockets that the object accepted, or those with the label
      [tag]. *)

  val tags : t -> Cloudflare_worker.Websocket.t -> string list
  (** The labels of a socket. *)

  val set_websocket_auto_response : t -> (string * string) option -> unit
  (** [set_websocket_auto_response state (Some (request, response))]
      answers each text message [request] with [response] without waking
      the object up, for instance to answer pings. [None] removes the
      automatic response. *)
end

type alarm_info = {
  retry_count : int;  (** How many times the alarm has been retried. *)
  is_retry : bool;  (** Whether this call is a retry. *)
}
(** What the [alarm] handler is told. *)

type websocket_handlers = {
  message :
    Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.message ->
    unit Lwt.t;
      (** A message arrived on a socket. *)
  close :
    Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.close_event ->
    unit Lwt.t;
      (** The client closed the connection. Call
          [Cloudflare_worker.Websocket.close] to complete the closing
          handshake. *)
  error : Cloudflare_worker.Websocket.t -> string -> unit Lwt.t;
      (** The connection failed, for the reason given. *)
}
(** The handlers of hibernating WebSockets, those accepted with
    {!State.accept_websocket}. *)

val websocket_handlers :
  ?close:
    (Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.close_event ->
    unit Lwt.t) ->
  ?error:(Cloudflare_worker.Websocket.t -> string -> unit Lwt.t) ->
  (Cloudflare_worker.Websocket.t ->
  Cloudflare_worker.Websocket.message ->
  unit Lwt.t) ->
  websocket_handlers
(** [websocket_handlers message] is the handlers with [message] for
    messages. By default, [close] completes the closing handshake,
    returning the client's code when it is 1000 or between 3000 and 4999,
    and [error] does nothing. *)

type rpc = unit Cloudflare_rpc.handler
(** The implementation of a method. *)

val implement : ('a, 'b) Method.t -> ('a -> 'b Lwt.t) -> rpc
(** [implement m f] implements the method [m] with [f]. *)

val implement_js :
  string ->
  (Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any Lwt.t) ->
  rpc
(** [implement_js name f] implements the method [name], with JavaScript
    arguments and result. Raises [Invalid_argument] for a name that the
    runtime reserves, as {!Cloudflare_rpc.Method.v} does. *)

type instance
(** The handlers of an object. *)

val instance :
  ?fetch:(Cloudflare_worker.request -> Cloudflare_worker.response Lwt.t) ->
  ?alarm:(alarm_info -> unit Lwt.t) ->
  ?websocket:websocket_handlers ->
  ?methods:rpc list ->
  unit ->
  instance
(** [instance ()] is an object's handlers: [fetch] for the requests of
    {!Stub.fetch}, [alarm] for its alarm, [websocket] for its hibernating
    WebSockets, and [methods] for its RPC methods. *)

val define : string -> (State.t -> Cloudflare_worker.env -> instance) -> unit
(** [define name create] implements the class [name]. The runtime calls
    [create] when an object starts, and again when it restarts after
    leaving memory. Since [create] cannot wait for anything, load the
    object's state lazily, or with {!State.block_concurrency_while}.

    Several objects can live in one isolate, sharing the OCaml program's
    global variables: keep an object's state in [create]'s closure.

    Call [define] during initialisation, before [Cloudflare_worker.run]; it
    raises [Invalid_argument] after. When an exception escapes a handler,
    the call fails: the runtime logs the exception, the caller gets an
    error with its message, which an OCaml caller sees as
    [Cloudflare_lwt.Error], and a failed alarm is retried. *)
