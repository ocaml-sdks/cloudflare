open Js_of_ocaml
module J = Cloudflare_js

type any = Js.Unsafe.any

let meth o m args = Js.Unsafe.meth_call o m args

module Id = struct
  type t = any

  let to_string id = J.str (meth id "toString" [||])
  let name id = J.opt J.str (Js.Unsafe.get id "name")
  let equal a b = J.bool (meth a "equals" [| b |])
end

type stub = any

let location_options location_hint =
  J.obj [ ("locationHint", Option.map J.js_str location_hint) ]

module Namespace = struct
  type t = any

  let of_env env name = Js.Unsafe.get env (Js.string name)

  let id_from_name ns name =
    J.sync ~what:"idFromName" (fun () ->
        meth ns "idFromName" [| J.js_str name |])

  let id_from_string ns s =
    J.sync ~what:"idFromString" (fun () ->
        meth ns "idFromString" [| J.js_str s |])

  let new_unique_id ?jurisdiction ns =
    J.sync ~what:"newUniqueId" (fun () ->
        meth ns "newUniqueId"
          [| J.obj [ ("jurisdiction", Option.map J.js_str jurisdiction) ] |])

  let get ?location_hint ns id =
    J.sync ~what:"get" (fun () ->
        meth ns "get" [| id; location_options location_hint |])

  let get_by_name ?location_hint ns name =
    J.sync ~what:"getByName" (fun () ->
        meth ns "getByName" [| J.js_str name; location_options location_hint |])
end

module Method = Cloudflare_rpc.Method

module Stub = struct
  type t = stub

  let id s = Js.Unsafe.get s "id"
  let name s = J.opt J.str (Js.Unsafe.get s "name")

  let fetch s (r : Cloudflare_worker.request) : Cloudflare_worker.response Lwt.t
      =
    Lwt.map Js.Unsafe.coerce
      (J.call ~what:"Durable Object fetch" s "fetch" [| Js.Unsafe.inject r |])

  let call_js = Cloudflare_rpc.call_js
  let call = Cloudflare_rpc.call
end

module Storage = struct
  type t = any

  let call ~what st m args =
    J.call ~what:("Durable Object storage " ^ what) st m args

  let get st codec key =
    Lwt.map
      (J.opt (J.decode ~what:key codec))
      (call ~what:"get" st "get" [| J.js_str key |])

  let put st codec key v =
    Lwt.bind (Lwt.wrap (fun () -> J.encode codec v)) @@ fun v ->
    Lwt.map ignore (call ~what:"put" st "put" [| J.js_str key; v |])

  let delete st key =
    Lwt.map J.bool (call ~what:"delete" st "delete" [| J.js_str key |])

  let delete_all st =
    Lwt.map ignore (call ~what:"deleteAll" st "deleteAll" [||])

  let array_from = Js.Unsafe.get (Js.Unsafe.get Js.Unsafe.global "Array") "from"

  let list ?prefix ?start ?start_after ?end_ ?reverse ?limit st codec =
    let s = Option.map J.js_str in
    let options =
      J.obj
        [
          ("prefix", s prefix);
          ("start", s start);
          ("startAfter", s start_after);
          ("end", s end_);
          ("reverse", Option.map (fun b -> Js.Unsafe.inject (Js.bool b)) reverse);
          ( "limit",
            Option.map
              (fun n -> Js.Unsafe.inject (Js.number_of_float (float_of_int n)))
              limit );
        ]
    in
    Lwt.map
      (fun map ->
        List.map
          (fun entry ->
            match J.list entry with
            | [ k; v ] ->
                let k = J.str k in
                (k, J.decode ~what:k codec v)
            | _ -> assert false)
          (J.list (Js.Unsafe.fun_call array_from [| map |])))
      (call ~what:"list" st "list" [| options |])

  let get_alarm st =
    Lwt.map (J.opt J.float) (call ~what:"getAlarm" st "getAlarm" [||])

  let set_alarm st t =
    Lwt.map ignore
      (call ~what:"setAlarm" st "setAlarm"
         [| Js.Unsafe.inject (Js.number_of_float t) |])

  let delete_alarm st =
    Lwt.map ignore (call ~what:"deleteAlarm" st "deleteAlarm" [||])

  let sync st = Lwt.map ignore (call ~what:"sync" st "sync" [||])

  module Sql = struct
    type meta = { rows_read : float; rows_written : float }

    let js_of_param : Cloudflare_d1.param -> any = function
      | Null -> Js.Unsafe.inject Js.null
      | Int i -> Js.Unsafe.inject (Js.number_of_float (float_of_int i))
      | Float f -> Js.Unsafe.inject (Js.number_of_float f)
      | Text s -> J.js_str s
      | Bool b -> Js.Unsafe.inject (Js.number_of_float (if b then 1. else 0.))

    let cursor params st sql =
      meth (Js.Unsafe.get st "sql") "exec"
        (Array.of_list (J.js_str sql :: List.map js_of_param params))

    let exec ?(params = []) st row sql =
      let rows =
        J.sync ~what:"SQL" (fun () ->
            meth (cursor params st sql) "toArray" [||])
      in
      J.decode ~what:"SQL result" (Jsont.list row) rows

    let run ?(params = []) st sql =
      J.sync ~what:"SQL" (fun () ->
          let c = cursor params st sql in
          ignore (meth c "toArray" [||]);
          {
            rows_read = J.float (Js.Unsafe.get c "rowsRead");
            rows_written = J.float (Js.Unsafe.get c "rowsWritten");
          })

    let database_size st =
      J.sync ~what:"SQL databaseSize" (fun () ->
          J.float (Js.Unsafe.get (Js.Unsafe.get st "sql") "databaseSize"))
  end

  (* An OCaml exception raised by [f] goes through JS (which rolls back)
     as a JS error, and is raised again here. *)
  let transaction_sync st f =
    let result = ref None in
    let callback () =
      match f () with
      | v -> result := Some (Ok v)
      | exception e ->
          result := Some (Error e);
          Js.Js_error.raise_
            (Js.Js_error.of_error
               (Js.Unsafe.coerce (Cloudflare_stream.js_error_of_exn e)))
    in
    (try
       ignore
         (meth st "transactionSync"
            [| Js.Unsafe.inject (Js.wrap_callback callback) |])
     with Js.Js_error.Exn e -> (
       match !result with
       | Some (Error _) -> ()
       | _ ->
           raise
             (J.error
                (J.message ~what:"transactionSync"
                   (Js.Unsafe.inject (Js.Js_error.to_error e))))));
    match !result with
    | Some (Ok v) -> v
    | Some (Error e) -> raise e
    | None -> raise (J.error "transactionSync: no result")
end

let console_error msg =
  ignore
    (meth (Js.Unsafe.get Js.Unsafe.global "console") "error" [| J.js_str msg |])

let logged what t =
  Lwt.catch t (fun e ->
      console_error
        (Printf.sprintf "Uncaught exception in %s: %s" what
           (Printexc.to_string e));
      Lwt.fail e)

module State = struct
  type t = any

  let id st = Js.Unsafe.get st "id"
  let storage st = Js.Unsafe.get st "storage"

  let container st =
    J.opt Cloudflare_worker_bindings.Container.of_any
      (Js.Unsafe.get st "container")

  let wait_until st t =
    ignore
      (meth st "waitUntil"
         [|
           Cloudflare_stream.promise_of_lwt (logged "waitUntil" (fun () -> t));
         |])

  let block_concurrency_while st f =
    let result = ref None in
    let callback () =
      Cloudflare_stream.promise_of_lwt
        (Lwt.map (fun v -> result := Some v) (Lwt.apply f ()))
    in
    Lwt.map
      (fun _ ->
        match !result with
        | Some v -> v
        | None -> raise (J.error "blockConcurrencyWhile: no result"))
      (J.call ~what:"blockConcurrencyWhile" st "blockConcurrencyWhile"
         [| Js.Unsafe.inject (Js.wrap_callback callback) |])

  module Ws = Cloudflare_worker.Websocket

  let accept_websocket ?tags st ws =
    let args =
      match tags with
      | None -> [| Ws.to_any ws |]
      | Some l -> [| Ws.to_any ws; J.array (List.map J.js_str l) |]
    in
    J.sync ~what:"acceptWebSocket" (fun () ->
        ignore (meth st "acceptWebSocket" args))

  let websockets ?tag st =
    let args = match tag with None -> [||] | Some t -> [| J.js_str t |] in
    List.map Ws.of_any
      (J.list
         (J.sync ~what:"getWebSockets" (fun () -> meth st "getWebSockets" args)))

  let tags st ws =
    List.map J.str
      (J.list
         (J.sync ~what:"getTags" (fun () ->
              meth st "getTags" [| Ws.to_any ws |])))

  let set_websocket_auto_response st pair =
    let args =
      match pair with
      | None -> [||]
      | Some (req, resp) ->
          [|
            Js.Unsafe.new_obj
              (Js.Unsafe.get Js.Unsafe.global "WebSocketRequestResponsePair")
              [| J.js_str req; J.js_str resp |];
          |]
    in
    J.sync ~what:"setWebSocketAutoResponse" (fun () ->
        ignore (meth st "setWebSocketAutoResponse" args))
end

type alarm_info = { retry_count : int; is_retry : bool }

type websocket_handlers = {
  message :
    Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.message ->
    unit Lwt.t;
  close :
    Cloudflare_worker.Websocket.t ->
    Cloudflare_worker.Websocket.close_event ->
    unit Lwt.t;
  error : Cloudflare_worker.Websocket.t -> string -> unit Lwt.t;
}

let websocket_handlers
    ?(close =
      fun ws (e : Cloudflare_worker.Websocket.close_event) ->
        (try
           if e.code = 1000 || (e.code >= 3000 && e.code <= 4999) then
             Cloudflare_worker.Websocket.close ~code:e.code ~reason:e.reason ws
           else Cloudflare_worker.Websocket.close ws
         with _ -> ());
        Lwt.return_unit) ?(error = fun _ _ -> Lwt.return_unit) message =
  { message; close; error }

(* Handlers return promises, rejected with readable JS errors on failure
   (which workerd logs, and reports to the caller). *)
let promise f x = Cloudflare_stream.promise_of_lwt (Lwt.apply f x)

type rpc = unit Cloudflare_rpc.handler

let implement m f = Cloudflare_rpc.implement m (fun () -> f)
let implement_js name f = Cloudflare_rpc.implement_js name (fun () -> f)

type instance = any

let js_method h =
  Js.Unsafe.inject
    (Js.Unsafe.callback_with_arguments (fun (args : Js.Unsafe.any_js_array) ->
         Cloudflare_rpc.dispatch h ()
           (Array.of_list (J.list (Js.Unsafe.inject args)))))

let instance ?fetch ?alarm ?websocket ?(methods = []) () =
  let handler f =
    Js.Unsafe.inject (Js.Unsafe.callback_with_arity 1 (promise f))
  in
  let handler2 f =
    Js.Unsafe.inject
      (Js.Unsafe.callback_with_arity 2 (fun a b -> promise (f a) b))
  in
  let module Ws = Cloudflare_worker.Websocket in
  let ws_handlers =
    match websocket with
    | None -> []
    | Some h ->
        [
          ( "webSocketMessage",
            Some
              (handler2 (fun ws data ->
                   h.message (Ws.of_any ws) (Ws.message_of_any data))) );
          ( "webSocketClose",
            Some
              (Js.Unsafe.inject
                 (Js.Unsafe.callback_with_arity 4
                    (fun ws code reason was_clean ->
                      promise
                        (fun () ->
                          h.close (Ws.of_any ws)
                            (Ws.close_event_of_any code reason was_clean))
                        ()))) );
          ( "webSocketError",
            Some
              (handler2 (fun ws err ->
                   h.error (Ws.of_any ws) (J.message ~what:"WebSocket" err))) );
        ]
  in
  [
    ( "fetch",
      Option.map
        (fun f ->
          handler (fun r -> Lwt.map Js.Unsafe.inject (f (Js.Unsafe.coerce r))))
        fetch );
    ( "alarm",
      Option.map
        (fun f ->
          handler (fun info ->
              let get k d conv =
                if J.absent info then d
                else Option.value ~default:d (J.opt conv (Js.Unsafe.get info k))
              in
              f
                {
                  retry_count =
                    get "retryCount" 0 (fun v -> int_of_float (J.float v));
                  is_retry = get "isRetry" false J.bool;
                }))
        alarm );
    ( "methods",
      Some
        (J.obj
           (List.map
              (fun h -> (Cloudflare_rpc.name h, Some (js_method h)))
              methods)) );
  ]
  @ ws_handlers
  |> J.obj

let define cls create =
  Cloudflare_worker.Exports.add "durableObjects" cls
    (Js.Unsafe.inject
       (Js.Unsafe.callback_with_arity 2 (fun (state : any) (env : any) ->
            match create state env with
            | o -> o
            | exception e ->
                console_error
                  (Printf.sprintf
                     "Uncaught exception creating Durable Object %s: %s" cls
                     (Printexc.to_string e));
                Js.Js_error.raise_
                  (Js.Js_error.of_error
                     (Js.Unsafe.coerce (Cloudflare_stream.js_error_of_exn e))))))
