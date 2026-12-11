(* Durable Objects in direct style, with Eio: a class (Counter) and a
   Worker calling it. GET / runs the scenario of checks/do_check.
   Coordination inside an object (?name= picks the object, ?base= is a
   sleep_server.py or https://httpbin.org):
   /do-wait     a request to the object waits on an Eio.Promise of the
                object (with no I/O of its own pending), then fetches
   /do-resolve  another request resolves it *)

open Js_of_ocaml
module D = Cloudflare_durable_object_eio
module W = Cloudflare_worker
module E = Cloudflare_worker_eio

let increment = D.Method.v "increment" Jsont.int Jsont.int
let boom = D.Method.v "boom" Jsont.string (Jsont.null ())
let echo_big = D.Method.v "echoBig" Jsont.number Jsont.number

type row = { name : string; size : float }

let row_jsont =
  Jsont.Object.map (fun name size -> { name; size })
  |> Jsont.Object.mem "name" Jsont.string ~enc:(fun r -> r.name)
  |> Jsont.Object.mem "size" Jsont.number ~enc:(fun r -> r.size)
  |> Jsont.Object.finish

let now () =
  Js.float_of_number
    (Js.Unsafe.meth_call (Js.Unsafe.get Js.Unsafe.global "Date") "now" [||])

(* A response after [ms] milliseconds. *)
let fetch_sleep base ms =
  let url =
    if String.ends_with ~suffix:"httpbin.org" base then
      Printf.sprintf "%s/delay/%g" base (float ms /. 1000.)
    else Printf.sprintf "%s/sleep?ms=%d" base ms
  in
  let r = E.fetch (W.Request.make url) in
  ignore (E.await r##text);
  Printf.sprintf "slept %d (HTTP %d)" ms (W.Response.status r)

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
  Printf.sprintf "insert: rows_written %.0f; %s; %s" m.rows_written
    (String.concat ", "
       (List.map (fun r -> Printf.sprintf "%s=%.0f" r.name r.size) rows))
    rolled_back

let () =
  D.define "Counter" (fun state _env ->
      let storage = D.State.storage state in
      let count = ref 0 and starts = ref 0 in
      D.State.init state (fun () ->
          incr starts;
          count :=
            Option.value (D.Storage.get storage Jsont.int "count") ~default:0);
      (* Coordination between the object's requests. *)
      let waiting = ref (Eio.Promise.create ()) in
      let fetch req =
        let q k = Option.value ~default:"" (W.Request.query req k) in
        match W.Request.path req with
        | "/sql" -> W.Response.text (sql_check storage)
        | "/alarm" ->
            D.Storage.delete_alarm storage;
            ignore (D.Storage.delete storage "alarm");
            D.Storage.set_alarm storage (now () +. 200.);
            W.Response.text
              (Printf.sprintf "alarm set: %b"
                 (Option.is_some (D.Storage.get_alarm storage)))
        | "/alarm-result" ->
            W.Response.text
              (Option.value
                 (D.Storage.get storage Jsont.string "alarm")
                 ~default:"not yet")
        | "/kv" ->
            List.iter
              (fun k ->
                D.Storage.put storage Jsont.int ("p/" ^ k) (String.length k))
              [ "a"; "bb"; "ccc" ];
            D.Storage.put storage Jsont.int "q/x" 0;
            let l = D.Storage.list ~prefix:"p/" storage Jsont.int in
            let r =
              D.Storage.list ~prefix:"p/" ~reverse:true ~limit:2 storage
                Jsont.int
            in
            let d = D.Storage.delete storage "p/a" in
            let d' = D.Storage.delete storage "p/a" in
            let l' = D.Storage.list ~prefix:"p/" storage Jsont.int in
            let show l =
              String.concat ","
                (List.map (fun (k, v) -> Printf.sprintf "%s:%d" k v) l)
            in
            W.Response.text
              (Printf.sprintf
                 "list %s; reversed, limit 2: %s; delete: %b then %b; after: %s"
                 (show l) (show r) d d' (show l'))
        | "/wait" ->
            let p, _ = !waiting in
            let v = Eio.Promise.await p in
            let t = fetch_sleep (q "base") 200 in
            D.Storage.put storage Jsont.string "woken" v;
            W.Response.text
              (Printf.sprintf
                 "woken with %S, then fetched %S and wrote to storage" v t)
        | "/resolve" ->
            let _, r = !waiting in
            waiting := Eio.Promise.create ();
            Eio.Promise.resolve r (q "value");
            W.Response.text "resolved"
        | p ->
            W.Response.text
              ~headers:[ ("X-Object", D.Id.to_string (D.State.id state)) ]
              (Printf.sprintf "%s %s, count %d" (W.Request.meth req) p !count)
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
                D.Storage.put storage Jsont.int "count" !count;
                !count);
            D.implement boom (fun msg -> failwith msg);
            D.implement echo_big (fun x ->
                D.Storage.put storage Jsont.number "big" x;
                Option.get (D.Storage.get storage Jsont.number "big"));
            D.implement_js "starts" (fun _ -> Js.Unsafe.inject !starts);
          ]
        ())

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

let error_message f =
  match f () with
  | _ -> "no error"
  | exception Cloudflare_runtime.Error (Runtime msg) ->
      "Cloudflare_runtime.Error: " ^ msg
  | exception e -> "other: " ^ Printexc.to_string e

let counter env = D.Namespace.of_env env "COUNTER"

let scenario env =
  let ns = counter env in
  let buf = Buffer.create 1024 in
  let run =
    Printf.sprintf "%08x" (Random.State.bits (Random.State.make_self_init ()))
  in
  let a = D.Namespace.get_by_name ns (run ^ "-a")
  and b = D.Namespace.get_by_name ns (run ^ "-b") in
  let x1 = D.Stub.call a increment 1 in
  let x2 = D.Stub.call a increment 10 in
  let y1 = D.Stub.call b increment 5 in
  line buf "increment: a %d then %d, b %d (isolated)" x1 x2 y1;
  let a' = D.Namespace.get ns (D.Namespace.id_from_name ns (run ^ "-a")) in
  line buf "same name, new stub: count %d; ids equal: %b"
    (D.Stub.call a' increment 0)
    (D.Id.equal (D.Stub.id a) (D.Stub.id a'));
  let id_string = D.Id.to_string (D.Stub.id a) in
  let a'' = D.Namespace.get ns (D.Namespace.id_from_string ns id_string) in
  line buf "id_from_string (%d hex digits): count %d" (String.length id_string)
    (D.Stub.call a'' increment 0);
  line buf "id_from_string \"not-an-id\": %s"
    (error_message (fun () -> D.Namespace.id_from_string ns "not-an-id"));
  let big = (2. ** 40.) +. 1. in
  let big' = D.Stub.call a echo_big big in
  line buf "echoBig 2^40+1: %.0f (%s)" big'
    (if big' = big then "exact" else "WRONG");
  line buf "boom: %s"
    (error_message (fun () -> D.Stub.call a boom "raised inside the object"));
  let starts = D.Stub.call_js a "starts" [||] in
  line buf "call_js starts: %d (init ran once)"
    (int_of_float (Js.float_of_number (Js.Unsafe.coerce starts)));
  let fetch path =
    let r =
      D.Stub.fetch a
        (W.Request.make ~meth:"POST" ~body:"x" ("http://do" ^ path))
    in
    (r, E.await_lwt (W.Response.body r))
  in
  let r, body = fetch "/hello" in
  line buf "fetch: [%d] %s; X-Object is the id: %b" (W.Response.status r) body
    (W.Response.header r "X-Object" = Some id_string);
  line buf "storage: %s" (snd (fetch "/kv"));
  line buf "sql: %s" (snd (fetch "/sql"));
  let alarm = snd (fetch "/alarm") in
  let rec wait n =
    let r = snd (fetch "/alarm-result") in
    if r <> "not yet" || n = 0 then r
    else (
      Js_of_ocaml_eio.Eio_js.sleep 0.1;
      wait (n - 1))
  in
  line buf "%s; %s" alarm (wait 50);
  Buffer.contents buf

let fetch req env _ctx =
  let q k = Option.value ~default:"" (W.Request.query req k) in
  let obj () = D.Namespace.get_by_name (counter env) ("coord-" ^ q "name") in
  let to_object path =
    E.await_lwt
      (W.Response.body
         (D.Stub.fetch (obj ()) (W.Request.make ("http://do" ^ path))))
  in
  match W.Request.path req with
  | "/" -> W.Response.text (scenario env)
  | "/do-wait" -> W.Response.text (to_object ("/wait?base=" ^ q "base") ^ "\n")
  | "/do-resolve" ->
      W.Response.text (to_object ("/resolve?value=" ^ q "value") ^ "\n")
  | _ -> W.Response.text ~status:404 "not found\n"

let () = E.run ~fetch ()
