open Js_of_ocaml
open Js_of_ocaml_lwt

type request = Fetch.request Js.t
type response = Fetch.response Js.t
type env = Js.Unsafe.any
type ctx = Js.Unsafe.any

let console_error msg = Console.console##error (Js.string msg)

(* Lwt threads become JS promises rejected with readable JS errors, never
   with raw OCaml exceptions. *)
let to_promise = Cloudflare_stream.promise_of_lwt

let logged what t =
  Lwt.catch (fun () -> t) (fun e ->
      console_error (Printf.sprintf "Uncaught exception in %s: %s" what (Printexc.to_string e));
      Lwt.fail e)

let wait_until (ctx : ctx) t = ignore (Js.Unsafe.meth_call ctx "waitUntil" [| to_promise (logged "waitUntil" t) |])

class type search_params = object
  method get : Js.js_string Js.t -> Js.js_string Js.t Js.opt Js.meth
end

class type url = object
  method pathname : Js.js_string Js.t Js.readonly_prop
  method searchParams : search_params Js.t Js.readonly_prop
end

let url_constr : (Js.js_string Js.t -> url Js.t) Js.constr = Js.Unsafe.global##._URL

module Request = struct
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
  let query r k = Option.map Js.to_string (Js.Opt.to_option ((parsed r)##.searchParams##get (Js.string k)))
  let header (r : request) k = Option.map Js.to_string (Js.Opt.to_option (r##.headers##get (Js.string k)))
  let body (r : request) = Lwt.map Typed_array.String.of_arrayBuffer (Promise.to_lwt r##arrayBuffer)

  let body_stream (r : request) =
    let b = Js.Unsafe.get r "body" in
    if Js.Unsafe.equals b Js.null then None else Some (Cloudflare_stream.of_any b)

  let json codec r =
    Lwt.map
      (fun s -> match Jsont_bytesrw.decode_string codec s with Ok v -> v | Error e -> failwith e)
      (body r)
end

module Response = struct
  let make ?status ?(headers = []) body =
    let init = Fetch.empty_response_init () in
    Option.iter (fun s -> init##.status := s) status;
    init##.headers := Fetch.headers_of_list headers;
    new%js Fetch.response_with_init
      (Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string body)))
      init

  let stream ?status ?(headers = []) s =
    let init = Fetch.empty_response_init () in
    Option.iter (fun st -> init##.status := st) status;
    init##.headers := Fetch.headers_of_list headers;
    new%js Fetch.response_with_init (Cloudflare_stream.to_any s) init

  let with_type ct headers = if List.mem_assoc "content-type" (List.map (fun (k, v) -> (String.lowercase_ascii k, v)) headers) then headers else ("Content-Type", ct) :: headers
  let text ?status ?(headers = []) s = make ?status ~headers:(with_type "text/plain; charset=utf-8" headers) s

  let json ?status ?(headers = []) codec v =
    match Jsont_bytesrw.encode_string codec v with
    | Ok s -> make ?status ~headers:(with_type "application/json" headers) s
    | Error e -> invalid_arg ("Cloudflare_worker.Response.json: " ^ e)

  let clone (r : response) = r##clone
  let status (r : response) = r##.status
  let header (r : response) k = Option.map Js.to_string (Js.Opt.to_option (r##.headers##get (Js.string k)))
  let body (r : response) = Lwt.map Typed_array.String.of_arrayBuffer (Promise.to_lwt r##arrayBuffer)

  let body_stream (r : response) =
    let b = Js.Unsafe.get r "body" in
    if Js.Unsafe.equals b Js.null then None else Some (Cloudflare_stream.of_any b)
end

let fetch (r : request) : response Lwt.t =
  Lwt.map Js.Unsafe.coerce
    (Cloudflare_js.call ~what:"fetch" (Js.Unsafe.inject Js.Unsafe.global) "fetch" [| Js.Unsafe.inject r |])

module Cache = struct
  type t = Js.Unsafe.any

  let caches () = Js.Unsafe.get Js.Unsafe.global "caches"
  let default () = Js.Unsafe.get (caches ()) "default"
  let open_ name = Cloudflare_js.call ~what:"caches.open" (caches ()) "open" [| Cloudflare_js.js_str name |]

  let options ignore_method =
    Cloudflare_js.obj [ ("ignoreMethod", Option.map (fun b -> Js.Unsafe.inject (Js.bool b)) ignore_method) ]

  let match_ ?ignore_method c (r : request) : response option Lwt.t =
    Lwt.map (Cloudflare_js.opt Js.Unsafe.coerce)
      (Cloudflare_js.call ~what:"cache match" c "match" [| Js.Unsafe.inject r; options ignore_method |])

  let put c (r : request) (resp : response) =
    Lwt.map ignore (Cloudflare_js.call ~what:"cache put" c "put" [| Js.Unsafe.inject r; Js.Unsafe.inject resp |])

  let delete ?ignore_method c (r : request) =
    Lwt.map Cloudflare_js.bool (Cloudflare_js.call ~what:"cache delete" c "delete" [| Js.Unsafe.inject r; options ignore_method |])
end

module Exports = struct
  let registered = ref false
  let table : (string * (string * Js.Unsafe.any) list ref) list ref = ref []

  let add kind name v =
    if !registered then failwith "Cloudflare_worker.Exports.add: called after Cloudflare_worker.run";
    match List.assoc_opt kind !table with
    | Some l -> l := (name, v) :: !l
    | None -> table := (kind, ref [ (name, v) ]) :: !table

  let to_js () =
    List.map (fun (kind, l) -> (kind, Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list !l)))) !table
end

let var (env : env) name =
  let v = Js.Unsafe.get env (Js.string name) in
  if Js.Unsafe.equals v Js.null || Js.to_string (Js.typeof v) <> "string" then None else Some (Js.to_string v)

type scheduled_event = { cron : string; scheduled_time : float }

module Queue_batch = struct
  type t = Js.Unsafe.any
  type message = Js.Unsafe.any

  let queue b = Js.to_string (Js.Unsafe.get b "queue")
  let messages b = Array.to_list (Js.to_array (Js.Unsafe.coerce (Js.Unsafe.get b "messages") : message Js.js_array Js.t))

  let message m =
    {
      Cloudflare_queues.id = Js.to_string (Js.Unsafe.get m "id");
      timestamp_ms = Js.float_of_number (Js.Unsafe.meth_call (Js.Unsafe.get m "timestamp") "getTime" [||]);
      attempts = Js.Unsafe.get m "attempts";
      body = Queue_binding.body_of_js (Js.Unsafe.get m "body");
    }

  let delay_options delay_seconds =
    match delay_seconds with
    | None -> [||]
    | Some d -> [| Js.Unsafe.inject (Js.Unsafe.obj [| ("delaySeconds", Js.Unsafe.inject d) |]) |]

  let ack m = ignore (Js.Unsafe.meth_call m "ack" [||])
  let retry ?delay_seconds m = ignore (Js.Unsafe.meth_call m "retry" (delay_options delay_seconds))
  let ack_all b = ignore (Js.Unsafe.meth_call b "ackAll" [||])
  let retry_all ?delay_seconds b = ignore (Js.Unsafe.meth_call b "retryAll" (delay_options delay_seconds))
end

let run ?fetch ?(methods = []) ?scheduled ?queue () =
  let handlers = ref [] in
  (* Called as f(env, ctx, ...args) by the entry point's class. *)
  let js_method h =
    Js.Unsafe.inject
      (Js.Unsafe.callback_with_arguments (fun (args : Js.Unsafe.any_js_array) ->
           match Cloudflare_js.list (Js.Unsafe.inject args) with
           | env :: ctx :: args -> Cloudflare_rpc.dispatch h (env, ctx) (Array.of_list args)
           | _ -> invalid_arg "RPC method called without env and ctx"))
  in
  if methods <> [] then
    handlers :=
      ("methods", Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list (List.map (fun h -> (Cloudflare_rpc.name h, js_method h)) methods))))
      :: !handlers;
  Option.iter
    (fun f ->
      let handle req env ctx =
        to_promise
          (Lwt.catch
             (fun () -> f req env ctx)
             (fun e ->
               console_error ("Uncaught exception in fetch handler: " ^ Printexc.to_string e);
               Lwt.return (Response.text ~status:500 "Internal Server Error\n")))
      in
      handlers := ("fetch", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    fetch;
  Option.iter
    (fun f ->
      let handle controller env ctx =
        let ev =
          {
            cron = Js.to_string (Js.Unsafe.get controller "cron");
            scheduled_time = Js.float_of_number (Js.Unsafe.get controller "scheduledTime");
          }
        in
        to_promise (logged "scheduled handler" (f ev env ctx))
      in
      handlers := ("scheduled", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    scheduled;
  Option.iter
    (fun f ->
      let handle batch env ctx = to_promise (logged "queue handler" (f batch env ctx)) in
      handlers := ("queue", Js.Unsafe.inject (Js.wrap_callback handle)) :: !handlers)
    queue;
  Exports.registered := true;
  ignore
    (Js.Unsafe.fun_call
       (Js.Unsafe.get Js.Unsafe.global "__ocaml_register")
       [| Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list (Exports.to_js () @ !handlers))) |])
