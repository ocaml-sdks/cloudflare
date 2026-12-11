open Js_of_ocaml

type request = Fetch.request Js.t
type response = Fetch.response Js.t
type env = Js.Unsafe.any
type ctx = Js.Unsafe.any

let console_error msg = Console.console##error (Js.string msg)

(* Lwt threads become JS promises rejected with readable JS errors, never
   with raw OCaml exceptions. *)
let to_promise = Cloudflare_stream.promise_of_lwt

let logged what f =
  Lwt.catch f (fun e ->
      console_error
        (Printf.sprintf "Uncaught exception in %s: %s" what
           (Printexc.to_string e));
      Lwt.fail e)

let wait_until (ctx : ctx) t =
  ignore
    (Js.Unsafe.meth_call ctx "waitUntil"
       [| to_promise (logged "waitUntil" (fun () -> t)) |])

class type search_params = object
  method get : Js.js_string Js.t -> Js.js_string Js.t Js.opt Js.meth
end

class type url = object
  method pathname : Js.js_string Js.t Js.readonly_prop
  method searchParams : search_params Js.t Js.readonly_prop
end

let url_constr : (Js.js_string Js.t -> url Js.t) Js.constr =
  Js.Unsafe.global##._URL

module Request = struct
  type t = request

  let to_any (r : t) = Js.Unsafe.inject r
  let of_any v : t = Js.Unsafe.coerce v

  let make ?(meth = "GET") ?(headers = []) ?body url =
    let init = Fetch.empty_request_init () in
    init##._method := Js.string meth;
    init##.headers := Fetch.headers_of_list headers;
    Option.iter (fun b -> init##.body := Cloudflare_js.bytes b) body;
    new%js Fetch.request_with_init (Js.string url) init

  let url (r : request) = Js.to_string r##.url
  let meth (r : request) = Js.to_string r##._method
  let parsed (r : request) = new%js url_constr r##.url
  let path r = Js.to_string (parsed r)##.pathname

  let query r k =
    Option.map Js.to_string
      (Js.Opt.to_option ((parsed r)##.searchParams##get (Js.string k)))

  let header (r : request) k =
    Option.map Js.to_string (Js.Opt.to_option (r##.headers##get (Js.string k)))

  let body (r : request) =
    Lwt.map Cloudflare_js.bytes_of_buffer
      (Cloudflare_js.call ~what:"Request.body" (Js.Unsafe.inject r)
         "arrayBuffer" [||])

  let body_stream (r : request) =
    let b = Js.Unsafe.get r "body" in
    if Js.Unsafe.equals b Js.null then None
    else Some (Cloudflare_stream.of_any b)

  let json codec r =
    Lwt.bind (body r) (fun s ->
        match Cloudflare_runtime.decode_json codec s with
        | Ok v -> Lwt.return v
        | Error e -> Lwt.fail (Cloudflare_js.error ("Request.json: " ^ e)))
end

module Websocket_base = struct
  module J = Cloudflare_js

  type t = Js.Unsafe.any
  type message = Text of string | Binary of string

  let pair () =
    let p =
      Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "WebSocketPair") [||]
    in
    (Js.Unsafe.get p "0", Js.Unsafe.get p "1")

  (* Binary messages as ArrayBuffers, not Blobs (workerd's default for
     accepted sockets), which can only be read asynchronously. *)
  let array_buffers ws = Js.Unsafe.set ws "binaryType" (Js.string "arraybuffer")

  let accept ws =
    array_buffers ws;
    J.sync ~what:"WebSocket accept" (fun () ->
        ignore (J.meth_call ws "accept" [||]))

  let send ws m =
    let data = match m with Text s -> J.js_str s | Binary b -> J.bytes b in
    J.sync ~what:"WebSocket send" (fun () ->
        ignore (J.meth_call ws "send" [| data |]))

  let send_json ws codec v =
    match
      Cloudflare_runtime.Tagged.protect (fun () ->
          Jsont_bytesrw.encode_string' codec v)
    with
    | Ok s -> send ws (Text s)
    | Error e ->
        invalid_arg
          ("Cloudflare_worker.Websocket.send_json: "
          ^ Cloudflare_runtime.json_error e)

  let json codec = function
    | Text s | Binary s -> (
        match Cloudflare_runtime.decode_json codec s with
        | Ok v -> v
        | Error e ->
            raise
              (Cloudflare_runtime.Error
                 (Cloudflare_runtime.Runtime ("Websocket.json: " ^ e))))

  let close ?code ?reason ws =
    let args =
      match (code, reason) with
      | None, None -> [||]
      | _ ->
          [|
            Js.Unsafe.inject
              (Js.number_of_float
                 (float_of_int (Option.value code ~default:1000)));
            J.js_str (Option.value reason ~default:"");
          |]
    in
    J.sync ~what:"WebSocket close" (fun () ->
        ignore (J.meth_call ws "close" args))

  type ready_state = Connecting | Open | Closing | Closed

  let ready_state ws =
    match int_of_float (J.float (Js.Unsafe.get ws "readyState")) with
    | 0 -> Connecting
    | 1 -> Open
    | 2 -> Closing
    | _ -> Closed

  type close_event = { code : int; reason : string; was_clean : bool }

  let is_array_buffer_view v =
    J.bool
      (J.meth_call
         (Js.Unsafe.get Js.Unsafe.global "ArrayBuffer")
         "isView" [| v |])

  (* Text frames are strings; binary ones ArrayBuffers (or ArrayBufferViews). *)
  let message_of_js (d : Js.Unsafe.any) =
    if Js.to_string (Js.typeof d) = "string" then Text (J.str d)
    else if Js.instanceof d (Js.Unsafe.get Js.Unsafe.global "ArrayBuffer") then
      Binary (J.bytes_of_buffer d)
    else if is_array_buffer_view d then
      Binary
        (Typed_array.String.of_uint8Array
           (Js.Unsafe.new_obj
              (Js.Unsafe.get Js.Unsafe.global "Uint8Array")
              [|
                Js.Unsafe.get d "buffer";
                Js.Unsafe.get d "byteOffset";
                Js.Unsafe.get d "byteLength";
              |]))
    else
      raise
        (J.error
           "WebSocket message: unsupported binary payload (expected \
            ArrayBuffer or ArrayBufferView)")

  let close_event_of_js code reason was_clean =
    {
      code = (if J.absent code then 1005 else int_of_float (J.float code));
      reason = (if J.absent reason then "" else J.str reason);
      was_clean = (not (J.absent was_clean)) && J.bool was_clean;
    }

  (* One chain of handlers per socket across message, close and error events. *)
  let chains = Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "WeakMap") [||]
  let next_task : (unit -> unit Lwt.t) ref = ref (fun () -> Lwt.return_unit)

  let enqueue_on ws task =
    let enq = J.meth_call chains "get" [| ws |] in
    let enq =
      if J.absent enq then (
        let last = ref Lwt.return_unit in
        let f () =
          let t = !next_task in
          (next_task := fun () -> Lwt.return_unit);
          last := Lwt.bind !last t
        in
        let cb = Js.Unsafe.inject (Js.wrap_callback f) in
        ignore (J.meth_call chains "set" [| ws; cb |]);
        cb)
      else enq
    in
    next_task := task;
    ignore (Js.Unsafe.fun_call enq [||])

  let listen ws event f =
    let handler (e : Js.Unsafe.any) =
      enqueue_on ws (fun () ->
          Lwt.catch
            (fun () -> f e)
            (fun exn ->
              console_error
                (Printf.sprintf "Uncaught exception in WebSocket %s handler: %s"
                   event (Printexc.to_string exn));
              Lwt.return_unit))
    in
    ignore
      (J.meth_call ws "addEventListener"
         [| J.js_str event; Js.Unsafe.inject (Js.wrap_callback handler) |])

  let on_message ws f =
    array_buffers ws;
    listen ws "message" (fun e -> f (message_of_js (Js.Unsafe.get e "data")))

  let on_close ws f =
    listen ws "close" (fun e ->
        f
          (close_event_of_js (Js.Unsafe.get e "code") (Js.Unsafe.get e "reason")
             (Js.Unsafe.get e "wasClean")))

  let on_error ws f =
    listen ws "error" (fun e ->
        let err = Js.Unsafe.get e "error" in
        f
          (if J.absent err then J.message ~what:"WebSocket" e
           else J.message ~what:"WebSocket" err))

  let set_attachment ws codec v =
    let v = J.encode codec v in
    J.sync ~what:"serializeAttachment" (fun () ->
        ignore (J.meth_call ws "serializeAttachment" [| v |]))

  let attachment ws codec =
    J.opt
      (J.decode ~what:"WebSocket attachment" codec)
      (J.sync ~what:"deserializeAttachment" (fun () ->
           J.meth_call ws "deserializeAttachment" [||]))

  let message_of_any = message_of_js
  let close_event_of_any = close_event_of_js
  let of_response (r : response) = J.opt Fun.id (Js.Unsafe.get r "webSocket")
  let to_any ws = ws
  let of_any ws = ws
end

module Response = struct
  type t = response

  let to_any (r : t) = Js.Unsafe.inject r
  let of_any v : t = Js.Unsafe.coerce v

  let make ?status ?(headers = []) body =
    let init = Fetch.empty_response_init () in
    Option.iter (fun s -> init##.status := s) status;
    init##.headers := Fetch.headers_of_list headers;
    (* Pass null for empty body so null-body statuses (204, 205, 304) succeed. *)
    let js_body =
      if body = "" then Js.Unsafe.inject Js.null
      else
        Js.Unsafe.inject
          (Typed_array.Bytes.to_uint8Array (Bytes.of_string body))
    in
    new%js Fetch.response_with_init js_body init

  let stream ?status ?(headers = []) s =
    let init = Fetch.empty_response_init () in
    Option.iter (fun st -> init##.status := st) status;
    init##.headers := Fetch.headers_of_list headers;
    new%js Fetch.response_with_init (Cloudflare_stream.to_any s) init

  let websocket ?(headers = []) ws =
    let init = Fetch.empty_response_init () in
    init##.status := 101;
    init##.headers := Fetch.headers_of_list headers;
    Js.Unsafe.set init "webSocket" ws;
    new%js Fetch.response_with_init (Js.Unsafe.inject Js.null) init

  let with_type ct headers =
    if
      List.exists
        (fun (k, _) -> String.lowercase_ascii k = "content-type")
        headers
    then headers
    else ("Content-Type", ct) :: headers

  let text ?status ?(headers = []) s =
    make ?status ~headers:(with_type "text/plain; charset=utf-8" headers) s

  let json ?status ?(headers = []) codec v =
    match
      Cloudflare_runtime.Tagged.protect (fun () ->
          Jsont_bytesrw.encode_string' codec v)
    with
    | Ok s -> make ?status ~headers:(with_type "application/json" headers) s
    | Error e ->
        invalid_arg
          ("Cloudflare_worker.Response.json: " ^ Cloudflare_runtime.json_error e)

  let clone (r : response) = r##clone
  let status (r : response) = r##.status

  let header (r : response) k =
    Option.map Js.to_string (Js.Opt.to_option (r##.headers##get (Js.string k)))

  let body (r : response) =
    Lwt.map Cloudflare_js.bytes_of_buffer
      (Cloudflare_js.call ~what:"Response.body" (Js.Unsafe.inject r)
         "arrayBuffer" [||])

  let body_stream (r : response) =
    let b = Js.Unsafe.get r "body" in
    if Js.Unsafe.equals b Js.null then None
    else Some (Cloudflare_stream.of_any b)
end

let fetch (r : request) : response Lwt.t =
  Lwt.map Js.Unsafe.coerce
    (Cloudflare_js.call ~what:"fetch"
       (Js.Unsafe.inject Js.Unsafe.global)
       "fetch"
       [| Js.Unsafe.inject r |])

module Websocket = struct
  include Websocket_base

  let connect ?(headers = []) ?(fetch = fetch) url =
    let headers =
      if
        List.exists (fun (k, _) -> String.lowercase_ascii k = "upgrade") headers
      then headers
      else ("Upgrade", "websocket") :: headers
    in
    Lwt.bind (fetch (Request.make ~headers url)) @@ fun r ->
    match of_response r with
    | Some ws ->
        accept ws;
        Lwt.return ws
    | None ->
        Lwt.fail
          (Cloudflare_js.error
             (Printf.sprintf "WebSocket connection to %s: HTTP %d, not upgraded"
                url (Response.status r)))
end

module Cache = struct
  type t = Js.Unsafe.any

  let caches () = Js.Unsafe.get Js.Unsafe.global "caches"
  let default () = Js.Unsafe.get (caches ()) "default"

  let open_ name =
    Cloudflare_js.call ~what:"caches.open" (caches ()) "open"
      [| Cloudflare_js.js_str name |]

  let options ignore_method =
    Cloudflare_js.obj
      [
        ( "ignoreMethod",
          Option.map (fun b -> Js.Unsafe.inject (Js.bool b)) ignore_method );
      ]

  let match_ ?ignore_method c (r : request) : response option Lwt.t =
    Lwt.map
      (Cloudflare_js.opt Js.Unsafe.coerce)
      (Cloudflare_js.call ~what:"cache match" c "match"
         [| Js.Unsafe.inject r; options ignore_method |])

  let put c (r : request) (resp : response) =
    Lwt.map ignore
      (Cloudflare_js.call ~what:"cache put" c "put"
         [| Js.Unsafe.inject r; Js.Unsafe.inject resp |])

  let delete ?ignore_method c (r : request) =
    Lwt.map Cloudflare_js.bool
      (Cloudflare_js.call ~what:"cache delete" c "delete"
         [| Js.Unsafe.inject r; options ignore_method |])
end

module Exports = struct
  let registered = ref false
  let table : (string * (string * Js.Unsafe.any) list ref) list ref = ref []

  let add kind name v =
    if !registered then
      invalid_arg
        "Cloudflare_worker.Exports.add: called after Cloudflare_worker.run";
    match List.assoc_opt kind !table with
    | Some l -> l := (name, v) :: !l
    | None -> table := (kind, ref [ (name, v) ]) :: !table

  let ctx_of_any (c : Js.Unsafe.any) : ctx = c

  let to_js () =
    List.map
      (fun (kind, l) ->
        (kind, Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list !l))))
      !table
end

let var (env : env) name =
  let v = Js.Unsafe.get env (Js.string name) in
  if Js.Unsafe.equals v Js.null || Js.to_string (Js.typeof v) <> "string" then
    None
  else Some (Js.to_string v)

type scheduled_event = { cron : string; scheduled_time : float }

module Queue_batch = struct
  type t = Js.Unsafe.any
  type message = Js.Unsafe.any

  let queue b = Js.to_string (Js.Unsafe.get b "queue")

  let messages b =
    Array.to_list
      (Js.to_array
         (Js.Unsafe.coerce (Js.Unsafe.get b "messages")
           : message Js.js_array Js.t))

  let message m =
    let attempts = Js.Unsafe.get m "attempts" in
    {
      Cloudflare_queues.id = Js.to_string (Js.Unsafe.get m "id");
      timestamp_ms =
        Js.float_of_number
          (Js.Unsafe.meth_call (Js.Unsafe.get m "timestamp") "getTime" [||]);
      attempts =
        (if Cloudflare_js.absent attempts then 1
         else int_of_float (Cloudflare_js.float attempts));
      body = Queues.body_of_js (Js.Unsafe.get m "body");
    }

  let delay_options delay_seconds =
    match delay_seconds with
    | None -> [||]
    | Some d ->
        [|
          Js.Unsafe.inject
            (Js.Unsafe.obj [| ("delaySeconds", Js.Unsafe.inject d) |]);
        |]

  let ack m = ignore (Js.Unsafe.meth_call m "ack" [||])

  let retry ?delay_seconds m =
    ignore (Js.Unsafe.meth_call m "retry" (delay_options delay_seconds))

  let ack_all b = ignore (Js.Unsafe.meth_call b "ackAll" [||])

  let retry_all ?delay_seconds b =
    ignore (Js.Unsafe.meth_call b "retryAll" (delay_options delay_seconds))
end

let run ?fetch ?(methods = []) ?scheduled ?queue () =
  if !Exports.registered then
    invalid_arg "Cloudflare_worker.run: already called";
  let handlers = ref [] in
  (* Called as f(env, ctx, ...args) by the entry point's class. *)
  let js_method h =
    Js.Unsafe.inject
      (Js.Unsafe.callback_with_arguments (fun (args : Js.Unsafe.any_js_array) ->
           match Cloudflare_js.list (Js.Unsafe.inject args) with
           | env :: ctx :: args ->
               Cloudflare_rpc.dispatch h (env, ctx) (Array.of_list args)
           | _ -> invalid_arg "RPC method called without env and ctx"))
  in
  if methods <> [] then
    handlers :=
      ( "methods",
        Js.Unsafe.inject
          (Js.Unsafe.obj
             (Array.of_list
                (List.map
                   (fun h -> (Cloudflare_rpc.name h, js_method h))
                   methods))) )
      :: !handlers;
  Option.iter
    (fun f ->
      let handle req env ctx =
        to_promise
          (Lwt.catch
             (fun () -> f req env ctx)
             (fun e ->
               console_error
                 ("Uncaught exception in fetch handler: " ^ Printexc.to_string e);
               Lwt.return (Response.text ~status:500 "Internal Server Error\n")))
      in
      handlers :=
        ("fetch", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    fetch;
  Option.iter
    (fun f ->
      let handle controller env ctx =
        to_promise
          (logged "scheduled handler" (fun () ->
               let ev =
                 {
                   cron = Js.to_string (Js.Unsafe.get controller "cron");
                   scheduled_time =
                     Js.float_of_number
                       (Js.Unsafe.get controller "scheduledTime");
                 }
               in
               f ev env ctx))
      in
      handlers :=
        ("scheduled", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    scheduled;
  Option.iter
    (fun f ->
      let handle batch env ctx =
        to_promise (logged "queue handler" (fun () -> f batch env ctx))
      in
      handlers :=
        ("queue", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    queue;
  Exports.registered := true;
  ignore
    (Js.Unsafe.fun_call
       (Js.Unsafe.get Js.Unsafe.global "__ocaml_register")
       [|
         Js.Unsafe.inject
           (Js.Unsafe.obj (Array.of_list (Exports.to_js () @ !handlers)));
       |])

module Kv = Kv
module R2 = R2
module D1 = D1
module Queues = Queues
module Ai = Ai
module Rate_limit = Rate_limit
module Analytics_engine = Analytics_engine
module Service = Service
