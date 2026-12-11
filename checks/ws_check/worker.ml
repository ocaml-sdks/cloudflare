(* WebSockets.
   /echo                 (WebSocket) echo, in the Worker: text is echoed,
                         binary is reversed, "close-me" closes with 4000
   /room/NAME?user=U     (WebSocket) a chat room, a Durable Object with
                         hibernatable sockets: text is broadcast as "U: text";
                         "ping" is answered "pong" by the runtime;
                         "instance" gives the instance's creation time
   /who?room=NAME        the users connected to a room (RPC)
   /client               an OCaml client of a room, through the stub *)
open Lwt.Syntax
module W = Cloudflare_worker
module Ws = Cloudflare_worker.Websocket
module D = Cloudflare_durable_object

let user_jsont = Jsont.string

let who =
  Cloudflare_rpc.Method.v "who" (Jsont.null ()) Jsont.(list (list string))

let () =
  D.define "Room" (fun state _env ->
      D.State.set_websocket_auto_response state (Some ("ping", "pong"));
      (* When this instance was created: changes if the object hibernated. *)
      let created =
        Js_of_ocaml.Js.(
          float_of_number
            (Unsafe.meth_call (Unsafe.get Unsafe.global "Date") "now" [||]))
      in
      let fetch req =
        let user =
          Option.value (W.Request.query req "user") ~default:"anonymous"
        in
        let client, server = Ws.pair () in
        D.State.accept_websocket ~tags:[ "user:" ^ user ] state server;
        Ws.set_attachment server user_jsont user;
        Lwt.return (W.Response.websocket client)
      in
      let message ws = function
        | Ws.Text "instance" ->
            Ws.send ws
              (Text
                 (Printf.sprintf "instance %.0f, user %s" created
                    (Option.value (Ws.attachment ws user_jsont) ~default:"?")));
            Lwt.return_unit
        | Ws.Text t ->
            let user =
              Option.value (Ws.attachment ws user_jsont) ~default:"?"
            in
            List.iter
              (fun s -> Ws.send s (Text (user ^ ": " ^ t)))
              (D.State.websockets state);
            Lwt.return_unit
        | Binary b ->
            Ws.send ws (Text (Printf.sprintf "%d bytes" (String.length b)));
            Lwt.return_unit
      in
      D.instance ~fetch
        ~websocket:(D.websocket_handlers message)
        ~methods:
          [
            D.implement who (fun () ->
                Lwt.return
                  (List.map
                     (fun ws ->
                       Option.value (Ws.attachment ws user_jsont) ~default:"?"
                       :: D.State.tags state ws)
                     (D.State.websockets state)));
          ]
        ())

let echo () =
  let client, server = Ws.pair () in
  Ws.accept server;
  Ws.on_message server (function
    | Text "close-me" ->
        Ws.close ~code:4000 ~reason:"bye" server;
        Lwt.return_unit
    | Text t ->
        Ws.send server (Text ("echo: " ^ t));
        Lwt.return_unit
    | Binary b ->
        Ws.send server
          (Binary
             (String.init (String.length b) (fun i ->
                  b.[String.length b - 1 - i])));
        Lwt.return_unit);
  Ws.on_close server (fun e ->
      (try Ws.close ~code:e.code server with _ -> ());
      Lwt.return_unit);
  W.Response.websocket client

(* A client in OCaml: joins room NAME through the Durable Object stub. *)
let client env =
  let stub = D.Namespace.get_by_name (Env.room env) "ocaml-room" in
  let* ws = Ws.connect ~fetch:(D.Stub.fetch stub) "http://room/?user=ocaml" in
  let received, push = Lwt_stream.create () in
  Ws.on_message ws (fun m ->
      push (Some m);
      Lwt.return_unit);
  let next () =
    Lwt.pick
      [
        Lwt.map
          (function
            | Some (Ws.Text t) -> t
            | Some (Binary b) -> Printf.sprintf "binary %d" (String.length b)
            | None -> "closed")
          (Lwt_stream.get received);
        Lwt.map (fun () -> "timeout") (Js_of_ocaml_lwt.Lwt_js.sleep 5.);
      ]
  in
  Ws.send ws (Text "hello");
  let* r1 = next () in
  Ws.send ws (Text "ping");
  let* r2 = next () in
  Ws.send ws (Binary "\000\001\002");
  let* r3 = next () in
  let state =
    match Ws.ready_state ws with
    | Open -> "open"
    | Connecting -> "connecting"
    | Closing -> "closing"
    | Closed -> "closed"
  in
  let* users = D.Stub.call stub who () in
  Ws.close ws;
  Lwt.return
    (Printf.sprintf "client: %S, %S, %S; state %s; users %s\n" r1 r2 r3 state
       (String.concat " " (List.map (String.concat ",") users)))

let fetch req env _ctx =
  let path = W.Request.path req in
  let upgrade = W.Request.header req "Upgrade" = Some "websocket" in
  match String.split_on_char '/' path with
  | [ ""; "echo" ] when upgrade -> Lwt.return (echo ())
  | [ ""; "room"; name ] when upgrade ->
      D.Stub.fetch (D.Namespace.get_by_name (Env.room env) name) req
  | [ ""; "who" ] ->
      let name = Option.value (W.Request.query req "room") ~default:"" in
      let+ users =
        D.Stub.call (D.Namespace.get_by_name (Env.room env) name) who ()
      in
      W.Response.text
        (String.concat " " (List.map (String.concat ",") users) ^ "\n")
  | [ ""; "client" ] -> Lwt.map W.Response.text (client env)
  | _ ->
      Lwt.return
        (W.Response.text
           ~status:(if upgrade then 404 else 426)
           "WebSocket expected\n")

let () = W.run ~fetch ()
