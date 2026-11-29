(** Durable Objects in direct style, with Eio: calling them and
    implementing them. The same as [Cloudflare_durable_object], with
    direct-style functions instead of Lwt ones; see there for the
    details.

    {[
      module D = Cloudflare_durable_object_eio

      let increment = D.Method.v "increment" Jsont.int Jsont.int

      let () =
        D.define "Counter" (fun state _env ->
            let storage = D.State.storage state in
            D.instance
              ~methods:
                [ D.implement increment (fun by ->
                      let n = Option.value (D.Storage.get storage Jsont.int "n") ~default:0 + by in
                      D.Storage.put storage Jsont.int "n" n;
                      n) ]
              ())

      (* A caller. *)
      let n = D.Stub.call (D.Namespace.get_by_name (D.Namespace.of_env env "COUNTER") "global") increment 1
    ]}

    Each event delivered to an object (request, method call, alarm,
    WebSocket event) runs in its own group of fibers, resumed in that
    event's own context. Fibers of one object can share state and wake
    each other (e.g. through an [Eio.Promise] in the object's closure).

    Failures of the runtime raise [Cloudflare_runtime.Error (Runtime _)].
    The direct-style functions must be called from fibers (handlers);
    outside, waiting raises [Effect.Unhandled]. *)

(** {1 Calling Durable Objects} *)

module Id = Cloudflare_durable_object.Id

type stub = Cloudflare_durable_object.stub

module Namespace = Cloudflare_durable_object.Namespace
module Method = Cloudflare_durable_object.Method

module Stub : sig
  type t = stub

  val id : t -> Id.t
  val name : t -> string option
  val fetch : t -> Cloudflare_worker.request -> Cloudflare_worker.response
  val call : t -> ('a, 'b) Method.t -> 'a -> 'b
  val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
end

(** {1 Implementing Durable Objects} *)

module Storage : sig
  type t = Cloudflare_durable_object.Storage.t

  val get : t -> 'a Jsont.t -> string -> 'a option
  val put : t -> 'a Jsont.t -> string -> 'a -> unit
  val delete : t -> string -> bool
  val delete_all : t -> unit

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

  val get_alarm : t -> float option
  val set_alarm : t -> float -> unit
  val delete_alarm : t -> unit
  val sync : t -> unit

  module Sql = Cloudflare_durable_object.Storage.Sql

  val transaction_sync : t -> (unit -> 'a) -> 'a
end

module State : sig
  type t = Cloudflare_durable_object.State.t

  val id : t -> Id.t
  val storage : t -> Storage.t

  val wait_until : t -> (unit -> unit) -> unit
  (** Run [f] in a new group of fibers, kept running after the event. *)

  val container : t -> Cloudflare_worker_bindings.Container.t option

  val block_concurrency_while : t -> (unit -> 'a) -> 'a
  (** Deliver no other event to the object until [f ()] returns. From a
      handler (a fiber). *)

  val init : t -> (unit -> unit) -> unit
  (** For [create] (outside any fiber): run [f] in a new group of fibers,
      and deliver no other event to the object until it returns, e.g. to
      load the object's state. *)

  val accept_websocket : ?tags:string list -> t -> Cloudflare_worker.Websocket.t -> unit
  val websockets : ?tag:string -> t -> Cloudflare_worker.Websocket.t list
  val tags : t -> Cloudflare_worker.Websocket.t -> string list
  val set_websocket_auto_response : t -> (string * string) option -> unit
end

type alarm_info = Cloudflare_durable_object.alarm_info = { retry_count : int; is_retry : bool }
type websocket_handlers = Cloudflare_durable_object.websocket_handlers

val websocket_handlers :
  ?close:(Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.close_event -> unit) ->
  ?error:(Cloudflare_worker.Websocket.t -> string -> unit) ->
  (Cloudflare_worker.Websocket.t -> Cloudflare_worker.Websocket.message -> unit) ->
  websocket_handlers
(** By default, [close] completes the closing handshake, and [error] does
    nothing. *)

type rpc = Cloudflare_durable_object.rpc

val implement : ('a, 'b) Method.t -> ('a -> 'b) -> rpc
val implement_js : string -> (Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any) -> rpc

type instance = Cloudflare_durable_object.instance

val instance :
  ?fetch:(Cloudflare_worker.request -> Cloudflare_worker.response) ->
  ?alarm:(alarm_info -> unit) ->
  ?websocket:websocket_handlers ->
  ?methods:rpc list ->
  unit ->
  instance

val define : string -> (State.t -> Cloudflare_worker.env -> instance) -> unit
(** [define name create]: implement class [name], before
    [Cloudflare_worker_eio.run]. [create] runs outside any fiber, so it
    cannot wait: load state lazily, or with {!State.init}. *)
