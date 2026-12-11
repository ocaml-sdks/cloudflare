(* A JSON API for notes, on D1, with a KV read cache, R2 attachments and a
   queue of events.

   POST /notes                  {"title": ..., "body": ...}: create a note
   GET  /notes                  list the notes
   GET  /notes/ID               one note (cached in KV)
   PUT  /notes/ID/attachment    store the request body in R2
   GET  /notes/ID/attachment    fetch it back
   Creating a note sends an event to the queue; the queue handler logs it. *)

open Cloudflare_worker

let ( let* ) = Lwt.bind

type note = { id : float; title : string; body : string }

let note_jsont =
  Jsont.Object.map ~kind:"note" (fun id title body -> { id; title; body })
  |> Jsont.Object.mem "id" Jsont.number ~enc:(fun n -> n.id)
  |> Jsont.Object.mem "title" Jsont.string ~enc:(fun n -> n.title)
  |> Jsont.Object.mem "body" Jsont.string ~enc:(fun n -> n.body)
  |> Jsont.Object.finish

type draft = { title : string; body : string }

let draft_jsont =
  Jsont.Object.map ~kind:"draft" (fun title body -> { title; body })
  |> Jsont.Object.mem "title" Jsont.string ~enc:(fun (d : draft) -> d.title)
  |> Jsont.Object.mem "body" Jsont.string ~enc:(fun (d : draft) -> d.body)
  |> Jsont.Object.finish

let error status msg =
  Response.json ~status
    Jsont.(
      Object.map Fun.id
      |> Object.mem "error" string ~enc:Fun.id
      |> Object.finish)
    msg

let schema db =
  D1.run db
    "CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, title TEXT NOT \
     NULL, body TEXT NOT NULL)"

let create env req =
  let* body = Request.body req in
  (* A body that does not decode is the client's error (400); a failure of
     a binding is not, and makes a 500. *)
  match Cloudflare_runtime.decode_json draft_jsont body with
  | Error msg -> Lwt.return (error 400 msg)
  | Ok draft ->
      let db = Env.db env in
      let* meta =
        D1.run
          ~params:[ Text draft.title; Text draft.body ]
          db "INSERT INTO notes (title, body) VALUES (?, ?)"
      in
      let note =
        { id = meta.last_row_id; title = draft.title; body = draft.body }
      in
      let* () = Queues.send_json (Env.events env) note_jsont note in
      Lwt.return (Response.json ~status:201 note_jsont note)

let list env =
  Lwt.map
    (Response.json (Jsont.list note_jsont))
    (D1.all (Env.db env) note_jsont
       "SELECT id, title, body FROM notes ORDER BY id")

let get env id =
  let cache = Env.cache env and key = "note:" ^ id in
  let* cached = Kv.get_json cache note_jsont key in
  match cached with
  | Some n ->
      Lwt.return (Response.json ~headers:[ ("x-cache", "hit") ] note_jsont n)
  | None -> (
      let* n =
        D1.first ~params:[ Text id ] (Env.db env) note_jsont
          "SELECT id, title, body FROM notes WHERE id = ?"
      in
      match n with
      | None -> Lwt.return (error 404 "no such note")
      | Some n ->
          let* () = Kv.put_json ~expiration_ttl:60 cache note_jsont key n in
          Lwt.return
            (Response.json ~headers:[ ("x-cache", "miss") ] note_jsont n))

let put_attachment env req id =
  let* data = Request.body req in
  let content_type = Request.header req "content-type" in
  let* () = R2.put ?content_type (Env.files env) ("attachments/" ^ id) data in
  Lwt.return (Response.make ~status:204 "")

let get_attachment env id =
  let* o = R2.get (Env.files env) ("attachments/" ^ id) in
  match o with
  | None -> Lwt.return (error 404 "no attachment")
  | Some (info, data) ->
      let headers =
        match info.content_type with
        | Some c -> [ ("content-type", c) ]
        | None -> []
      in
      Lwt.return (Response.make ~headers data)

let fetch req env _ctx =
  let* () = Lwt.map ignore (schema (Env.db env)) in
  match (Request.meth req, String.split_on_char '/' (Request.path req)) with
  | "POST", [ ""; "notes" ] -> create env req
  | "GET", [ ""; "notes" ] -> list env
  | "GET", [ ""; "notes"; id ] -> get env id
  | "PUT", [ ""; "notes"; id; "attachment" ] -> put_attachment env req id
  | "GET", [ ""; "notes"; id; "attachment" ] -> get_attachment env id
  | _ -> Lwt.return (error 404 "not found")

let queue batch _env _ctx =
  List.iter
    (fun m ->
      let note = Cloudflare_queues.json note_jsont (Queue_batch.message m) in
      print_endline
        (Printf.sprintf "event: note %.0f created: %s" note.id note.title);
      Queue_batch.ack m)
    (Queue_batch.messages batch);
  Lwt.return_unit

let () = run ~fetch ~queue ()
