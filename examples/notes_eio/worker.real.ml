(* The notes API of ../notes (D1, a KV read cache, R2 attachments, a queue),
   in direct style with Eio: no Lwt, and concurrency with fibers (reading
   a note asks the cache and the database at the same time).

   POST /notes, GET /notes, GET /notes/ID, PUT and GET /notes/ID/attachment,
   as in ../notes. *)

module W = Cloudflare_worker_eio
module Kv = W.Kv
module D1 = W.D1
module R2 = W.R2
module Queues = W.Queues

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

let error_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "error" Jsont.string ~enc:Fun.id
  |> Jsont.Object.finish

let error status msg = W.Response.json ~status error_jsont msg

let create env req =
  (* A body that does not decode is the client's error (400); a failure of
     a binding is not, and makes a 500. *)
  match Cloudflare_runtime.decode_json draft_jsont (W.Request.body req) with
  | Error msg -> error 400 msg
  | Ok draft ->
      let meta =
        D1.run
          ~params:[ Text draft.title; Text draft.body ]
          (Env.db env) "INSERT INTO notes (title, body) VALUES (?, ?)"
      in
      let note =
        { id = meta.last_row_id; title = draft.title; body = draft.body }
      in
      Queues.send_json (Env.events env) note_jsont note;
      W.Response.json ~status:201 note_jsont note

let list env =
  W.Response.json (Jsont.list note_jsont)
    (D1.all (Env.db env) note_jsont
       "SELECT id, title, body FROM notes ORDER BY id")

(* The cache and the database at the same time (the request takes as long
   as the slower of the two, not both), the cache's answer first. *)
let get env id =
  let key = "note:" ^ id in
  let cached, stored =
    Eio.Fiber.pair
      (fun () -> Kv.get_json (Env.cache env) note_jsont key)
      (fun () ->
        D1.first ~params:[ Text id ] (Env.db env) note_jsont
          "SELECT id, title, body FROM notes WHERE id = ?")
  in
  match (cached, stored) with
  | Some n, _ -> W.Response.json ~headers:[ ("x-cache", "hit") ] note_jsont n
  | None, Some n ->
      Kv.put_json ~expiration_ttl:60 (Env.cache env) note_jsont key n;
      W.Response.json ~headers:[ ("x-cache", "miss") ] note_jsont n
  | None, None -> error 404 "no such note"

let put_attachment env req id =
  R2.put
    ?content_type:(W.Request.header req "content-type")
    (Env.files env) ("attachments/" ^ id) (W.Request.body req);
  W.Response.make ~status:204 ""

let get_attachment env id =
  match R2.get (Env.files env) ("attachments/" ^ id) with
  | None -> error 404 "no attachment"
  | Some (info, data) ->
      W.Response.make
        ~headers:
          (match info.content_type with
          | Some c -> [ ("content-type", c) ]
          | None -> [])
        data

let fetch req env _ctx =
  ignore
    (D1.run (Env.db env)
       "CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, title TEXT \
        NOT NULL, body TEXT NOT NULL)");
  match (W.Request.meth req, String.split_on_char '/' (W.Request.path req)) with
  | "POST", [ ""; "notes" ] -> create env req
  | "GET", [ ""; "notes" ] -> list env
  | "GET", [ ""; "notes"; id ] -> get env id
  | "PUT", [ ""; "notes"; id; "attachment" ] -> put_attachment env req id
  | "GET", [ ""; "notes"; id; "attachment" ] -> get_attachment env id
  | _ -> error 404 "not found"

let queue batch _env _ctx =
  List.iter
    (fun m ->
      let note =
        Cloudflare_queues.json note_jsont
          (Cloudflare_worker.Queue_batch.message m)
      in
      print_endline
        (Printf.sprintf "event: note %.0f created: %s" note.id note.title);
      Cloudflare_worker.Queue_batch.ack m)
    (Cloudflare_worker.Queue_batch.messages batch)

let () = W.run ~fetch ~queue ()
