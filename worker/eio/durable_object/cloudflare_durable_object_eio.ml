module D = Cloudflare_durable_object
module W = Cloudflare_worker_eio

let await = W.await_lwt
let to_lwt = W.to_lwt

module Id = D.Id

type stub = D.stub

module Namespace = D.Namespace
module Method = D.Method

module Stub = struct
  type t = stub

  let id = D.Stub.id
  let name = D.Stub.name
  let fetch t req = await (D.Stub.fetch t req)
  let call t m x = await (D.Stub.call t m x)
  let call_js t name args = await (D.Stub.call_js t name args)
end

module Storage = struct
  module S = D.Storage

  type t = S.t

  let get t codec k = await (S.get t codec k)
  let put t codec k v = await (S.put t codec k v)
  let delete t k = await (S.delete t k)
  let delete_all t = await (S.delete_all t)

  let list ?prefix ?start ?start_after ?end_ ?reverse ?limit t codec =
    await (S.list ?prefix ?start ?start_after ?end_ ?reverse ?limit t codec)

  let get_alarm t = await (S.get_alarm t)
  let set_alarm t at = await (S.set_alarm t at)
  let delete_alarm t = await (S.delete_alarm t)
  let sync t = await (S.sync t)

  module Sql = S.Sql

  let transaction_sync = S.transaction_sync
end

module State = struct
  module S = D.State

  type t = S.t

  let id = S.id
  let storage = S.storage
  let wait_until t f = S.wait_until t (to_lwt f)
  let container = S.container

  let block_concurrency_while t f =
    await (S.block_concurrency_while t (fun () -> to_lwt f))

  let init t f =
    ignore (S.block_concurrency_while t (fun () -> to_lwt f) : unit Lwt.t)

  let accept_websocket = S.accept_websocket
  let websockets = S.websockets
  let tags = S.tags
  let set_websocket_auto_response = S.set_websocket_auto_response
end

type alarm_info = D.alarm_info = { retry_count : int; is_retry : bool }
type websocket_handlers = D.websocket_handlers

let websocket_handlers ?close ?error message =
  let lift2 f a b = to_lwt (fun () -> f a b) in
  D.websocket_handlers ?close:(Option.map lift2 close)
    ?error:(Option.map lift2 error) (lift2 message)

type rpc = D.rpc

let implement m f = D.implement m (fun x -> to_lwt (fun () -> f x))

let implement_js name f =
  D.implement_js name (fun args -> to_lwt (fun () -> f args))

type instance = D.instance

let instance ?fetch ?alarm ?websocket ?methods () =
  let lift f x = to_lwt (fun () -> f x) in
  D.instance ?fetch:(Option.map lift fetch) ?alarm:(Option.map lift alarm)
    ?websocket ?methods ()

let define = D.define
