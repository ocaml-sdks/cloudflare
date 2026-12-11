(* Chat rooms, one Durable Object per room, with hibernatable WebSockets:
   the object can be evicted from memory while the connections stay open.

   GET /rooms/NAME/ws?user=U     join the room (WebSocket): each text
                                 message is broadcast to everyone in it
   GET /rooms/NAME/history       the last 20 messages (JSON)

   Messages are kept in the object's SQLite database; an alarm deletes the
   ones older than an hour. *)

open Lwt.Syntax
module D = Cloudflare_durable_object
module W = Cloudflare_worker
module Ws = W.Websocket

type message = { at : float; user : string; text : string }

let message_jsont =
  Jsont.Object.map ~kind:"message" (fun at user text -> { at; user; text })
  |> Jsont.Object.mem "at" Jsont.number ~enc:(fun m -> m.at)
  |> Jsont.Object.mem "user" Jsont.string ~enc:(fun m -> m.user)
  |> Jsont.Object.mem "text" Jsont.string ~enc:(fun m -> m.text)
  |> Jsont.Object.finish

(* The method the Worker calls, shared by both sides. *)
let history = D.Method.v "history" Jsont.int (Jsont.list message_jsont)
let hour = 3600_000.

(* A row with a nullable number: MIN(at) of no messages is null. *)
let oldest_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "oldest" (Jsont.option Jsont.number) ~enc:Fun.id
  |> Jsont.Object.finish

let () =
  D.define "Room" (fun state _env ->
      let storage = D.State.storage state in
      D.Storage.Sql.run storage
        "CREATE TABLE IF NOT EXISTS messages (at REAL NOT NULL, user TEXT NOT \
         NULL, text TEXT NOT NULL)"
      |> ignore;
      let broadcast m =
        List.iter
          (fun ws ->
            if Ws.ready_state ws = Open then Ws.send_json ws message_jsont m)
          (D.State.websockets state)
      in
      let fetch req =
        match W.Request.header req "upgrade" with
        | Some "websocket" ->
            let user =
              Option.value ~default:"anonymous" (W.Request.query req "user")
            in
            let client, server = Ws.pair () in
            D.State.accept_websocket state server;
            Ws.set_attachment server Jsont.string user;
            Lwt.return (W.Response.websocket client)
        | _ -> Lwt.return (W.Response.text ~status:426 "expected a WebSocket\n")
      in
      let message ws = function
        | Ws.Text text ->
            let user =
              Option.value ~default:"anonymous" (Ws.attachment ws Jsont.string)
            in
            let m = { at = Unix.gettimeofday () *. 1000.; user; text } in
            D.Storage.Sql.run
              ~params:[ Float m.at; Text m.user; Text m.text ]
              storage "INSERT INTO messages (at, user, text) VALUES (?, ?, ?)"
            |> ignore;
            broadcast m;
            let* alarm = D.Storage.get_alarm storage in
            if alarm = None then D.Storage.set_alarm storage (m.at +. hour)
            else Lwt.return_unit
        | Ws.Binary _ -> Lwt.return_unit
      in
      (* Delete the messages older than an hour, and come back when the
         oldest of the others will be. *)
      let alarm _ =
        let now = Unix.gettimeofday () *. 1000. in
        D.Storage.Sql.run
          ~params:[ Float (now -. hour) ]
          storage "DELETE FROM messages WHERE at < ?"
        |> ignore;
        match
          D.Storage.Sql.exec storage oldest_jsont
            "SELECT MIN(at) AS oldest FROM messages"
        with
        | [ Some oldest ] -> D.Storage.set_alarm storage (oldest +. hour)
        | _ -> Lwt.return_unit
      in
      D.instance ~fetch ~alarm
        ~websocket:(D.websocket_handlers message)
        ~methods:
          [
            D.implement history (fun n ->
                Lwt.return
                  (List.rev
                     (D.Storage.Sql.exec ~params:[ Int n ] storage message_jsont
                        "SELECT at, user, text FROM messages ORDER BY at DESC \
                         LIMIT ?")));
          ]
        ())

let fetch req env _ctx =
  match String.split_on_char '/' (W.Request.path req) with
  | [ ""; "rooms"; name; "ws" ] ->
      D.Stub.fetch (D.Namespace.get_by_name (Env.rooms env) name) req
  | [ ""; "rooms"; name; "history" ] ->
      let+ ms =
        D.Stub.call (D.Namespace.get_by_name (Env.rooms env) name) history 20
      in
      W.Response.json (Jsont.list message_jsont) ms
  | _ -> Lwt.return (W.Response.text ~status:404 "not found\n")

let () = W.run ~fetch ()
