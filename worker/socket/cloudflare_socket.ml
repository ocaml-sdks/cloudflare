open Js_of_ocaml
module J = Cloudflare_js

(* The reader and the writer lock the socket's streams: they are taken on
   first use, and released by [start_tls]. *)
type t = {
  socket : J.any;
  mutable reader : J.any option;
  mutable writer : J.any option;
}

type secure_transport = [ `Off | `On | `Starttls ]

let of_any socket = { socket; reader = None; writer = None }
let to_any t = t.socket

(* worker/shim/index.js imports connect from cloudflare:sockets and puts it
   there. *)
let connect_fn () =
  let f = Js.Unsafe.get Js.Unsafe.global "__cloudflare_connect" in
  if J.absent f then
    invalid_arg
      "Cloudflare_socket.connect: not in a Worker bundled by worker-bundle";
  f

let options secure_transport allow_half_open =
  J.obj
    [
      ( "secureTransport",
        Option.map
          (fun s ->
            J.js_str
              (match s with
              | `Off -> "off"
              | `On -> "on"
              | `Starttls -> "starttls"))
          secure_transport );
      ( "allowHalfOpen",
        Option.map (fun b -> Js.Unsafe.inject (Js.bool b)) allow_half_open );
    ]

let connect_any ?secure_transport ?allow_half_open address =
  let f = connect_fn () in
  of_any
    (J.sync ~what:"connect" (fun () ->
         Js.Unsafe.fun_call f
           [| address; options secure_transport allow_half_open |]))

let connect ?secure_transport ?allow_half_open address =
  connect_any ?secure_transport ?allow_half_open (J.js_str address)

let connect_to ?secure_transport ?allow_half_open ~hostname ~port () =
  connect_any ?secure_transport ?allow_half_open
    (J.obj
       [
         ("hostname", Some (J.js_str hostname));
         ( "port",
           Some (Js.Unsafe.inject (Js.number_of_float (float_of_int port))) );
       ])

type info = { remote_address : string option; local_address : string option }

let opened t =
  Lwt.map
    (fun i ->
      let field k =
        if J.absent i then None else J.opt J.str (Js.Unsafe.get i k)
      in
      {
        remote_address = field "remoteAddress";
        local_address = field "localAddress";
      })
    (J.await ~what:"Socket.opened" (Js.Unsafe.get t.socket "opened"))

let closed t =
  Lwt.map ignore
    (J.await ~what:"Socket.closed" (Js.Unsafe.get t.socket "closed"))

let secure_transport t =
  match J.opt J.str (Js.Unsafe.get t.socket "secureTransport") with
  | Some "on" -> `On
  | Some "starttls" -> `Starttls
  | _ -> `Off

let upgraded t = J.bool (Js.Unsafe.get t.socket "upgraded")

let lock ~what stream meth =
  J.sync ~what (fun () -> J.meth_call stream meth [||])

let reader t =
  match t.reader with
  | Some r -> r
  | None ->
      let r =
        lock ~what:"Socket.readable.getReader"
          (Js.Unsafe.get t.socket "readable")
          "getReader"
      in
      t.reader <- Some r;
      r

let writer t =
  match t.writer with
  | Some w -> w
  | None ->
      let w =
        lock ~what:"Socket.writable.getWriter"
          (Js.Unsafe.get t.socket "writable")
          "getWriter"
      in
      t.writer <- Some w;
      w

let read t =
  match reader t with
  | exception e -> Lwt.fail e
  | r ->
      Lwt.map
        (fun res ->
          if J.bool (Js.Unsafe.get res "done") then None
          else
            Some
              (Typed_array.String.of_uint8Array
                 (Js.Unsafe.coerce (Js.Unsafe.get res "value"))))
        (J.call ~what:"Socket read" r "read" [||])

let read_all t =
  let buf = Buffer.create 256 in
  let rec loop () =
    Lwt.bind (read t) (function
      | None -> Lwt.return (Buffer.contents buf)
      | Some c ->
          Buffer.add_string buf c;
          loop ())
  in
  loop ()

let release field =
  Option.iter
    (fun x ->
      try ignore (J.meth_call x "releaseLock" [||])
      with Js.Js_error.Exn _ -> ())
    field

let readable t =
  match t.reader with
  | None -> Cloudflare_stream.of_any (Js.Unsafe.get t.socket "readable")
  | Some _ ->
      (* Once read from, the socket's stream can't be a response body
         ("disturbed"): a new stream, fed by the reader. *)
      Cloudflare_stream.of_chunks (fun () -> read t)

let write t s =
  match writer t with
  | exception e -> Lwt.fail e
  | w -> Lwt.map ignore (J.call ~what:"Socket write" w "write" [| J.bytes s |])

let close_write t =
  match writer t with
  | exception e -> Lwt.fail e
  | w -> Lwt.map ignore (J.call ~what:"Socket close_write" w "close" [||])

let close t = Lwt.map ignore (J.call ~what:"Socket.close" t.socket "close" [||])

(* Local workerd logs that expectedServerHostname is unsupported, but uses
   it for the certificate check. The runtime also has an error for it
   ("The expectedServerHostname option is not currently supported in
   startTls."), so Cloudflare may refuse it. *)
let start_tls ?expected_server_hostname t =
  (* The old socket's streams are done with: the new socket has its own. *)
  release t.reader;
  release t.writer;
  t.reader <- None;
  t.writer <- None;
  let opts =
    J.obj
      [
        ("expectedServerHostname", Option.map J.js_str expected_server_hostname);
      ]
  in
  of_any
    (J.sync ~what:"Socket.startTls" (fun () ->
         J.meth_call t.socket "startTls" [| opts |]))
