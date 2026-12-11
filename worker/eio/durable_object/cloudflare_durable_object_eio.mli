(** Durable Objects in direct style, with Eio: calling them and
    implementing them.

    This module is {!Cloudflare_durable_object}, with the same types, but
    its functions wait for their results instead of returning Lwt
    promises, and its handlers are direct-style functions.
    {!Cloudflare_durable_object} and
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/durable_objects.html}Durable
    Objects} explain what Durable Objects are and how they behave.

    This Worker counts, in an object of the class [Counter], the requests
    for each path. The object's method [increment] adds to the count kept
    in its storage, and the Worker's [fetch] handler calls it on the
    object named after the path, through the namespace bound as
    [COUNTER]:
    {[
      module W = Cloudflare_worker_eio
      module D = Cloudflare_durable_object_eio

      let increment = D.Method.v "increment" Jsont.int Jsont.int

      let () =
        D.define "Counter" (fun state _env ->
            let storage = D.State.storage state in
            D.instance
              ~methods:
                [ D.implement increment (fun by ->
                      let n = Option.value (D.Storage.get storage Jsont.int "count") ~default:0 + by in
                      D.Storage.put storage Jsont.int "count" n;
                      n) ]
              ())

      let () =
        W.run
          ~fetch:(fun req env _ctx ->
            let counter = D.Namespace.get_by_name (D.Namespace.of_env env "COUNTER") (W.Request.path req) in
            W.Response.text (string_of_int (D.Stub.call counter increment 1)))
          ()
    ]}

    Each event that reaches an object, such as a request, a method call,
    an alarm or a WebSocket message, runs in a group of fibers of its own,
    resumed in that event's own context. The fibers of one object can
    share values and wake each other up, through an [Eio.Promise] kept in
    the object's closure for instance.

    The functions that wait must be called from a fiber, that is, from a
    handler. Outside one, waiting raises [Effect.Unhandled]. A failure of
    the runtime raises [Cloudflare_runtime.Error (Runtime msg)]. *)

(** {1 Calling Durable Objects} *)

module Id = Cloudflare_durable_object.Id
(** The identifiers of objects. *)

type stub = Cloudflare_durable_object.stub
(** A client for one object. *)

module Namespace = Cloudflare_durable_object.Namespace
(** All the objects of a class, through the Worker's binding: where stubs
    come from. *)

module Method = Cloudflare_durable_object.Method
(** RPC methods, described once for their callers and their
    implementation. *)

(** Stubs, whose calls wait for their results. *)
module Stub : sig
  type t = stub
  (** A client for one object. *)

  val id : t -> Id.t
  (** The object's identifier. *)

  val name : t -> string option
  (** The name the object's identifier was made from, if known. *)

  val fetch : t -> Cloudflare_worker.request -> Cloudflare_worker.response
  (** [fetch stub req] sends [req] to the object's [fetch] handler, and
      waits for its response. *)

  val call : t -> ('a, 'b) Method.t -> 'a -> 'b
  (** [call stub m arg] calls the method [m] of the object, and waits for
      its result. An exception raised by the method raises
      [Cloudflare_runtime.Error (Runtime msg)], with its message. *)

  val call_js :
    t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
  (** [call_js stub name args] calls the method [name], with JavaScript
      arguments and result, such as a method of an object written in
      JavaScript. *)
end

(** {1 Implementing Durable Objects} *)

(** The object's storage, as in {!Cloudflare_durable_object.Storage}, in
    direct style. *)
module Storage : sig
  type t = Cloudflare_durable_object.Storage.t
  (** The storage of one object. *)

  val get : t -> 'a Jsont.t -> string -> 'a option
  (** [get storage codec key] is the value of [key], decoded with [codec],
      or [None] if there is none. *)

  val put : t -> 'a Jsont.t -> string -> 'a -> unit
  (** [put storage codec key v] stores [v] under [key], encoded with
      [codec]. *)

  val delete : t -> string -> bool
  (** [delete storage key] deletes [key], and says whether it existed. *)

  val delete_all : t -> unit
  (** [delete_all storage] deletes all the object's storage. *)

  val list :
    ?prefix:string ->
    ?start:string ->
    ?start_after:string ->
    ?end_:string ->
    ?reverse:bool ->
    ?limit:int ->
    t ->
    'a Jsont.t ->
    (string * 'a) list
  (** [list storage codec] is the keys and values of [storage], in key
      order, as {!Cloudflare_durable_object.Storage.list} selects them. *)

  val get_alarm : t -> float option
  (** When the object's alarm is set to fire, in milliseconds since the
      epoch, if it is set. *)

  val set_alarm : t -> float -> unit
  (** [set_alarm storage time] sets the object's alarm to fire at [time],
      in milliseconds since the epoch, and replaces any other. *)

  val delete_alarm : t -> unit
  (** [delete_alarm storage] removes the object's alarm. *)

  val sync : t -> unit
  (** [sync storage] waits until the pending writes are durable. *)

  module Sql = Cloudflare_durable_object.Storage.Sql
  (** The object's SQLite database, whose calls do not wait. *)

  val transaction_sync : t -> (unit -> 'a) -> 'a
  (** [transaction_sync storage f] runs [f] in a transaction, for {!Sql}
      calls, and rolls it back if [f] raises. *)
end

(** The state of an object, as in {!Cloudflare_durable_object.State}, in
    direct style. *)
module State : sig
  type t = Cloudflare_durable_object.State.t
  (** The state of one object. *)

  val id : t -> Id.t
  (** The object's identifier. *)

  val storage : t -> Storage.t
  (** The object's storage. *)

  val wait_until : t -> (unit -> unit) -> unit
  (** [wait_until state f] runs [f] in a new group of fibers, which the
      object keeps running after the event that called it. *)

  val container : t -> Cloudflare_worker_bindings.Container.t option
  (** The object's container, for a class declared with one in the
      wrangler configuration. *)

  val block_concurrency_while : t -> (unit -> 'a) -> 'a
  (** [block_concurrency_while state f] runs [f], and delivers no other
      event to the object until [f] returns. Call it from a handler. *)

  val init : t -> (unit -> unit) -> unit
  (** [init state f] runs [f] in a new group of fibers, and delivers no
      event to the object until [f] returns. It is for the [create]
      function of {!define}, which runs outside any fiber, to load the
      object's state for instance. *)

  val accept_websocket :
    ?tags:string list -> t -> Cloudflare_worker.Websocket.t -> unit
  (** [accept_websocket state ws] accepts the hibernatable WebSocket [ws],
      whose events go to the [websocket] handlers of {!val-instance}, as
      {!Cloudflare_durable_object.State.accept_websocket} explains. *)

  val websockets : ?tag:string -> t -> Cloudflare_worker.Websocket.t list
  (** The open WebSockets that the object accepted, or those with the tag
      [tag]. *)

  val tags : t -> Cloudflare_worker.Websocket.t -> string list
  (** The tags that a WebSocket was accepted with. *)

  val set_websocket_auto_response : t -> (string * string) option -> unit
  (** [set_websocket_auto_response state (Some (request, response))]
      answers the text message [request] with [response], without waking
      the object up, for pings for instance. [None] stops it. *)
end

type alarm_info = Cloudflare_durable_object.alarm_info = {
  retry_count : int;
  is_retry : bool;
}
(** What the [alarm] handler is told: whether this call is a retry, after
    a failed one, and how many retries came before. *)

type websocket_handlers = Cloudflare_durable_object.websocket_handlers
(** The handlers of the events of hibernatable WebSockets. *)

val websocket_handlers :
  ?close:
    (Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.close_event ->
    unit) ->
  ?error:(Cloudflare_worker.Websocket.t -> string -> unit) ->
  (Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.message -> unit) ->
  websocket_handlers
(** [websocket_handlers message] is the handlers with [message] for
    messages, [close] for the closing of a connection by the client, and
    [error] for errors. Each event runs in a new group of fibers. By
    default, [close] completes the closing handshake, and [error] does
    nothing. *)

type rpc = Cloudflare_durable_object.rpc
(** The implementation of one method. *)

val implement : ('a, 'b) Method.t -> ('a -> 'b) -> rpc
(** [implement m f] implements the method [m] with [f]. Each call runs in
    a new group of fibers. *)

val implement_js :
  string ->
  (Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any) ->
  rpc
(** [implement_js name f] implements the method [name], whose arguments
    and result are JavaScript values. *)

type instance = Cloudflare_durable_object.instance
(** The handlers of one object. *)

val instance :
  ?fetch:(Cloudflare_worker.request -> Cloudflare_worker.response) ->
  ?alarm:(alarm_info -> unit) ->
  ?websocket:websocket_handlers ->
  ?methods:rpc list ->
  unit ->
  instance
(** [instance ()] is the handlers given: [fetch] for requests, [alarm]
    for the object's alarm, [websocket] for its hibernatable WebSockets,
    and [methods] for its RPC methods. Each event runs in a new group of
    fibers. *)

val define : string -> (State.t -> Cloudflare_worker.env -> instance) -> unit
(** [define name create] implements the class [name]: [create] makes the
    handlers of an object when it starts, or restarts after being evicted
    from memory. Call [define] during initialisation, before
    [Cloudflare_worker_eio.run], as {!Cloudflare_durable_object.define}
    explains.

    [create] runs outside any fiber, so it cannot wait. Load the object's
    state lazily, or with {!State.init}. *)
