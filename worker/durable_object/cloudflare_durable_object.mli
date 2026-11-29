(** Durable Objects: calling them, from any Worker, and implementing them
    in OCaml.

    A Durable Object is a single instance of a class, identified by an id,
    with its own transactional storage. Callers get a {!stub} from a
    namespace binding and send it requests ({!Stub.fetch}) or call its
    methods ({!Stub.call}).

    {[
      (* Shared by the callers and the implementation. *)
      let increment = Cloudflare_durable_object.Method.v "increment" Jsont.int Jsont.int

      (* The implementation. *)
      let () =
        Cloudflare_durable_object.define "Counter" (fun state _env ->
            let storage = Cloudflare_durable_object.State.storage state in
            Cloudflare_durable_object.instance
              ~methods:
                [ Cloudflare_durable_object.implement increment (fun by ->
                      let open Lwt.Syntax in
                      let* n = Cloudflare_durable_object.Storage.get storage Jsont.int "n" in
                      let n = Option.value n ~default:0 + by in
                      let+ () = Cloudflare_durable_object.Storage.put storage Jsont.int "n" n in
                      n) ]
              ())

      (* A caller, e.g. in a fetch handler. *)
      let stub = Cloudflare_durable_object.(Namespace.get_by_name (Namespace.of_env env "COUNTER") "global") in
      let* n = Cloudflare_durable_object.Stub.call stub increment 1 in ...
    ]}

    The class must also be declared in the wrangler configuration (a
    [durable_objects] binding and a migration, [new_sqlite_classes]) and
    exported by the bundle: [worker-bundle --durable-object Counter ...].

    Failures of the runtime (e.g. an exception inside the object, reported
    to its caller) are Lwt failures with [Cloudflare_lwt.Error (Runtime _)]. *)

(** {1 Calling Durable Objects} *)

module Id : sig
  type t

  val to_string : t -> string
  (** 64 hex digits; {!Namespace.id_from_string} turns it back into an id. *)

  val name : t -> string option
  (** The name the id was derived from, if known. *)

  val equal : t -> t -> bool
end

type stub
(** A client for one object. *)

module Namespace : sig
  type t
  (** A [durable_objects] binding: all the objects of a class. *)

  val of_env : Cloudflare_worker.env -> string -> t

  val id_from_name : t -> string -> Id.t
  (** The same name always gives the same object. *)

  val id_from_string : t -> string -> Id.t
  (** Raises [Cloudflare_lwt.Error] if the string is not an id of this
      namespace. *)

  val new_unique_id : ?jurisdiction:string -> t -> Id.t

  val get : ?location_hint:string -> t -> Id.t -> stub
  (** The object is created on first use. [location_hint]: e.g. ["weur"]. *)

  val get_by_name : ?location_hint:string -> t -> string -> stub
end

module Method = Cloudflare_rpc.Method
(** RPC methods, shared by callers and implementation. *)

module Stub : sig
  type t = stub

  val id : t -> Id.t
  val name : t -> string option

  val fetch : t -> Cloudflare_worker.request -> Cloudflare_worker.response Lwt.t
  (** Send a request to the object's [fetch] handler. *)

  val call : t -> ('a, 'b) Method.t -> 'a -> 'b Lwt.t
  (** Call a method of the object. *)

  val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any Lwt.t
  (** Call any method, with JS arguments and result (e.g. of an object
      written in JavaScript). *)
end

(** {1 Implementing Durable Objects} *)

(** The object's storage. Writes are durable once the next output (a
    response, a reply) is sent; reads and writes of one object are
    serialised. *)
module Storage : sig
  type t

  (** {2 Key-value API}

      Values are JS values (structured clones); here, the JSON encoding of
      OCaml values, so that they can be shared with JS code. *)

  val get : t -> 'a Jsont.t -> string -> 'a option Lwt.t
  val put : t -> 'a Jsont.t -> string -> 'a -> unit Lwt.t

  val delete : t -> string -> bool Lwt.t
  (** Whether the key existed. *)

  val delete_all : t -> unit Lwt.t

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
  (** Entries in key order. [start] is inclusive, [end_] exclusive. *)

  (** {2 Alarms}

      At most one alarm per object; when it fires, the [alarm] handler of
      the instance is called (and retried if it fails). Times are in ms
      since the epoch. *)

  val get_alarm : t -> float option Lwt.t
  val set_alarm : t -> float -> unit Lwt.t
  val delete_alarm : t -> unit Lwt.t

  val sync : t -> unit Lwt.t
  (** Wait until pending writes are durable. *)

  (** {2 SQL}

      SQLite, for classes declared with [new_sqlite_classes]. Calls are
      synchronous. *)

  module Sql : sig
    type meta = { rows_read : float; rows_written : float }

    val exec : ?params:Cloudflare_d1.param list -> t -> 'a Jsont.t -> string -> 'a list
    (** [exec storage row sql]: the rows of a query (of the last statement
        if there are several), decoded with [row] from a JSON object whose
        members are the columns. Raises [Cloudflare_lwt.Error] on SQL
        errors. Integers are JSON numbers: decode them with [Jsont.number]
        if they may exceed [max_int] (2{^30}-1 under wasm_of_ocaml). *)

    val run : ?params:Cloudflare_d1.param list -> t -> string -> meta
    (** A statement whose results are ignored. *)

    val database_size : t -> float
    (** In bytes. *)
  end

  val transaction_sync : t -> (unit -> 'a) -> 'a
  (** Run [f] in a transaction (for {!Sql} calls): rolled back if [f]
      raises. *)
end

module State : sig
  type t
  (** The state of one object ([ctx] in JS). *)

  val id : t -> Id.t
  val storage : t -> Storage.t

  val wait_until : t -> unit Lwt.t -> unit

  val container : t -> Cloudflare_worker_bindings.Container.t option
  (** The object's container, for classes declared with [[[containers]]]
      in the wrangler configuration: start it, reach its ports
      ([Cloudflare_worker_bindings.Container.get_tcp_port]), run commands
      ([Cloudflare_worker_bindings.Container.exec]). *)

  val block_concurrency_while : t -> (unit -> 'a Lwt.t) -> 'a Lwt.t
  (** Deliver no other event to the object until [f ()] terminates (e.g.
      to load state when the object is created). *)

  (** {2 Hibernatable WebSockets}

      Sockets accepted here keep their connection while the object is
      evicted from memory; their events go to the [websocket_*] handlers
      of {!val-instance} (of a new instance, if the object was evicted). Keep
      per-connection state in the socket's attachment
      ([Cloudflare_worker.Websocket.set_attachment]). *)

  val accept_websocket : ?tags:string list -> t -> Cloudflare_worker.Websocket.t -> unit
  (** [tags] (at most 10) select sockets for {!websockets}. *)

  val websockets : ?tag:string -> t -> Cloudflare_worker.Websocket.t list
  (** The open sockets accepted by the object (with tag [tag]). *)

  val tags : t -> Cloudflare_worker.Websocket.t -> string list

  val set_websocket_auto_response : t -> (string * string) option -> unit
  (** [Some (request, response)]: answer the text message [request] with
      [response] without waking the object up (e.g. for pings). *)
end

type alarm_info = { retry_count : int; is_retry : bool }

type websocket_handlers = {
  message : Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.message -> unit Lwt.t;
  close : Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.close_event -> unit Lwt.t;
      (** The connection is closed by the client: answer with
          [Cloudflare_worker.Websocket.close] to complete the closing
          handshake. *)
  error : Cloudflare_worker.Websocket.t -> string -> unit Lwt.t;
}
(** The events of hibernatable WebSockets ({!State.accept_websocket}). *)

val websocket_handlers :
  ?close:(Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.close_event -> unit Lwt.t) ->
  ?error:(Cloudflare_worker.Websocket.t -> string -> unit Lwt.t) ->
  (Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.message -> unit Lwt.t) ->
  websocket_handlers
(** By default, [close] completes the closing handshake, and [error] does
    nothing. *)

type rpc = unit Cloudflare_rpc.handler
(** The implementation of one method. *)

val implement : ('a, 'b) Method.t -> ('a -> 'b Lwt.t) -> rpc

val implement_js : string -> (Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any Lwt.t) -> rpc
(** A method with JS arguments and result. *)

type instance
(** The handlers of one object. *)

val instance :
  ?fetch:(Cloudflare_worker.request -> Cloudflare_worker.response Lwt.t) ->
  ?alarm:(alarm_info -> unit Lwt.t) ->
  ?websocket:websocket_handlers ->
  ?methods:rpc list ->
  unit ->
  instance

val define : string -> (State.t -> Cloudflare_worker.env -> instance) -> unit
(** [define name create]: implement class [name]. [create] is called when
    an object starts (or restarts after being evicted); load state lazily
    or with {!State.block_concurrency_while}. Several objects can live in
    one isolate, sharing the OCaml program's globals: keep the state of an
    object in [create]'s closure.

    Call [define] during initialisation, before [Cloudflare_worker.run]. An
    exception escaping a handler fails the call: the runtime logs it, the
    caller gets an error with its message ([Cloudflare_lwt.Error] for OCaml
    callers), and a failed alarm is retried. *)
