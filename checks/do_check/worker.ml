(* Durable Objects: a class implemented in OCaml (Counter), and a Worker
   calling it. GET / runs the scenario and prints one line per check. *)
open Lwt.Syntax
module D = Cloudflare_durable_object
module W = Cloudflare_worker

(* Methods, shared by the implementation and the callers. *)
let increment = D.Method.v "increment" Jsont.int Jsont.int
let boom = D.Method.v "boom" Jsont.string (Jsont.null ())
let echo_big = D.Method.v "echoBig" Jsont.number Jsont.number

type row = { name : string; size : float }

let row_jsont =
  Jsont.Object.map (fun name size -> { name; size })
  |> Jsont.Object.mem "name" Jsont.string ~enc:(fun r -> r.name)
  |> Jsont.Object.mem "size" Jsont.number ~enc:(fun r -> r.size)
  |> Jsont.Object.finish

(* SQL: create a table, insert (with a value above 2^30 and above 2^32),
   read back, and check that a failed transaction is rolled back. *)
let sql_check storage =
  let module Sql = D.Storage.Sql in
  ignore
    (Sql.run storage
       "CREATE TABLE IF NOT EXISTS files (name TEXT PRIMARY KEY, size REAL)");
  ignore (Sql.run storage "DELETE FROM files");
  let m =
    Sql.run storage "INSERT INTO files VALUES (?, ?), (?, ?)"
      ~params:[ Text "small"; Int 42; Text "big"; Float 6_000_000_123. ]
  in
  let rows =
    Sql.exec storage row_jsont "SELECT name, size FROM files ORDER BY name"
  in
  let rolled_back =
    match
      D.Storage.transaction_sync storage (fun () ->
          ignore (Sql.run storage "INSERT INTO files VALUES ('ghost', 1)");
          failwith "abort")
    with
    | () -> "not rolled back"
    | exception Failure _ ->
        let n =
          Sql.exec storage
            Jsont.(
              Object.map Fun.id
              |> Object.mem "n" int ~enc:Fun.id
              |> Object.finish)
            "SELECT count(*) AS n FROM files"
        in
        Printf.sprintf "%d rows after a failed transaction" (List.hd n)
  in
  let error =
    match Sql.exec storage Jsont.json "SELECT * FROM no_such_table" with
    | _ -> "no error"
    | exception Cloudflare_lwt.Error (Runtime msg) -> "error: " ^ msg
  in
  Printf.sprintf
    "insert: rows_written %.0f (table and index); %s; %s; %s; database size > \
     0: %b"
    m.rows_written
    (String.concat ", "
       (List.map (fun r -> Printf.sprintf "%s=%.0f" r.name r.size) rows))
    rolled_back error
    (Sql.database_size storage > 0.)

(* The class. The count is loaded once, when the object starts. *)
let () =
  D.define "Counter" (fun state _env ->
      let storage = D.State.storage state in
      let count = ref 0 in
      let starts = ref 0 in
      D.State.wait_until state Lwt.return_unit;
      ignore
        (D.State.block_concurrency_while state (fun () ->
             let+ n = D.Storage.get storage Jsont.int "count" in
             incr starts;
             count := Option.value n ~default:0));
      let fetch req =
        match W.Request.path req with
        | "/sql" -> Lwt.return (W.Response.text (sql_check storage))
        | "/alarm" ->
            let* () = D.Storage.delete_alarm storage in
            let* _ = D.Storage.delete storage "alarm" in
            let* () =
              D.Storage.set_alarm storage
                (Js_of_ocaml.Js.float_of_number
                   (Js_of_ocaml.Js.Unsafe.meth_call
                      (Js_of_ocaml.Js.Unsafe.get Js_of_ocaml.Js.Unsafe.global
                         "Date")
                      "now" [||])
                +. 200.)
            in
            let+ a = D.Storage.get_alarm storage in
            W.Response.text (Printf.sprintf "alarm set: %b" (Option.is_some a))
        | "/alarm-result" ->
            let+ v = D.Storage.get storage Jsont.string "alarm" in
            W.Response.text (Option.value v ~default:"not yet")
        | "/kv" ->
            let* () =
              Lwt_list.iter_s
                (fun k ->
                  D.Storage.put storage Jsont.int ("p/" ^ k) (String.length k))
                [ "a"; "bb"; "ccc" ]
            in
            let* () = D.Storage.put storage Jsont.int "q/x" 0 in
            let* l = D.Storage.list ~prefix:"p/" storage Jsont.int in
            let* r =
              D.Storage.list ~prefix:"p/" ~reverse:true ~limit:2 storage
                Jsont.int
            in
            let* d = D.Storage.delete storage "p/a" in
            let* d' = D.Storage.delete storage "p/a" in
            let+ l' = D.Storage.list ~prefix:"p/" storage Jsont.int in
            let show l =
              String.concat ","
                (List.map (fun (k, v) -> Printf.sprintf "%s:%d" k v) l)
            in
            W.Response.text
              (Printf.sprintf
                 "list %s; reversed, limit 2: %s; delete: %b then %b; after: %s"
                 (show l) (show r) d d' (show l'))
        | p ->
            Lwt.return
              (W.Response.text
                 ~headers:[ ("X-Object", D.Id.to_string (D.State.id state)) ]
                 (Printf.sprintf "%s %s, count %d" (W.Request.meth req) p !count))
      in
      let alarm (info : D.alarm_info) =
        D.Storage.put storage Jsont.string "alarm"
          (Printf.sprintf "alarm fired (retry count %d)" info.retry_count)
      in
      D.instance ~fetch ~alarm
        ~methods:
          [
            D.implement increment (fun by ->
                count := !count + by;
                let+ () = D.Storage.put storage Jsont.int "count" !count in
                !count);
            D.implement boom (fun msg -> failwith msg);
            D.implement echo_big (fun x ->
                let* () = D.Storage.put storage Jsont.number "big" x in
                let+ v = D.Storage.get storage Jsont.number "big" in
                Option.get v);
            D.implement_js "starts" (fun _ ->
                Lwt.return (Js_of_ocaml.Js.Unsafe.inject !starts));
          ]
        ())

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

let error_message f =
  Lwt.catch
    (fun () -> Lwt.map (fun _ -> "no error") (f ()))
    (function
      | Cloudflare_lwt.Error (Runtime msg) ->
          Lwt.return ("Cloudflare_lwt.Error: " ^ msg)
      | e -> Lwt.return ("other: " ^ Printexc.to_string e))

let scenario env =
  let ns = Env.counter env in
  let buf = Buffer.create 1024 in
  let run =
    Printf.sprintf "%08x" (Random.State.bits (Random.State.make_self_init ()))
  in
  let a = D.Namespace.get_by_name ns (run ^ "-a")
  and b = D.Namespace.get_by_name ns (run ^ "-b") in
  let* x1 = D.Stub.call a increment 1 in
  let* x2 = D.Stub.call a increment 10 in
  let* y1 = D.Stub.call b increment 5 in
  line buf "increment: a %d then %d, b %d (isolated)" x1 x2 y1;
  (* A new stub for the same name reaches the same object. *)
  let a' = D.Namespace.get ns (D.Namespace.id_from_name ns (run ^ "-a")) in
  let* x3 = D.Stub.call a' increment 0 in
  line buf "same name, new stub: count %d; ids equal: %b" x3
    (D.Id.equal (D.Stub.id a) (D.Stub.id a'));
  let id_string = D.Id.to_string (D.Stub.id a) in
  let a'' = D.Namespace.get ns (D.Namespace.id_from_string ns id_string) in
  let* x4 = D.Stub.call a'' increment 0 in
  line buf "id_from_string (%d hex digits): count %d" (String.length id_string)
    x4;
  let* bad =
    error_message (fun () ->
        Lwt.wrap (fun () -> D.Namespace.id_from_string ns "not-an-id"))
  in
  line buf "id_from_string \"not-an-id\": %s" bad;
  let big = (2. ** 40.) +. 1. in
  let* big' = D.Stub.call a echo_big big in
  line buf "echoBig 2^40+1: %.0f (%s)" big'
    (if big' = big then "exact" else "WRONG");
  let* e =
    error_message (fun () -> D.Stub.call a boom "raised inside the object")
  in
  line buf "boom: %s" e;
  let* starts = D.Stub.call_js a "starts" [||] in
  line buf "call_js starts: %d (block_concurrency_while ran once)"
    (int_of_float (Cloudflare_js.float starts));
  let fetch path =
    let* r =
      D.Stub.fetch a
        (W.Request.make ~meth:"POST" ~body:"x" ("http://do" ^ path))
    in
    let+ body = W.Response.body r in
    (r, body)
  in
  let* r, body = fetch "/hello" in
  line buf "fetch: [%d] %s; X-Object is the id: %b" (W.Response.status r) body
    (W.Response.header r "X-Object" = Some id_string);
  let* _, kv = fetch "/kv" in
  line buf "storage: %s" kv;
  let* _, sql = fetch "/sql" in
  line buf "sql: %s" sql;
  let* _, alarm = fetch "/alarm" in
  let rec wait n =
    let* _, r = fetch "/alarm-result" in
    if r <> "not yet" || n = 0 then Lwt.return r
    else Lwt.bind (Js_of_ocaml_lwt.Lwt_js.sleep 0.1) (fun () -> wait (n - 1))
  in
  let* fired = wait 50 in
  line buf "%s; %s" alarm fired;
  let* r =
    W.fetch (W.Request.make "http://localhost:1/") |> fun t ->
    error_message (fun () -> t)
  in
  line buf "W.fetch to a closed port: %s" r;
  Lwt.return (Buffer.contents buf)

let () =
  W.run
    ~fetch:(fun req env _ctx ->
      match W.Request.path req with
      | "/" -> Lwt.map W.Response.text (scenario env)
      | "/persist" ->
          (* Run twice: the count persists across requests. *)
          let+ n =
            D.Stub.call
              (D.Namespace.get_by_name (Env.counter env) "persist")
              increment 1
          in
          W.Response.text (Printf.sprintf "persist: count %d\n" n)
      | _ -> Lwt.return (W.Response.text ~status:404 "not found\n"))
    ()
