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
end

let var (env : env) name =
  let v = Js.Unsafe.get env (Js.string name) in
  if Js.Unsafe.equals v Js.null || Js.to_string (Js.typeof v) <> "string" then None else Some (Js.to_string v)

type scheduled_event = { cron : string; scheduled_time : float }

let run ?fetch ?scheduled () =
  let handlers = ref [] in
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
  ignore
    (Js.Unsafe.fun_call
       (Js.Unsafe.get Js.Unsafe.global "__ocaml_register")
       [| Js.Unsafe.inject (Js.Unsafe.obj (Array.of_list !handlers)) |])
