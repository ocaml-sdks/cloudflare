(* One D1 scenario, written once against Cloudflare_d1.S (any
   implementation and I/O library), on a fresh table
   that is dropped at the end. *)

type row = {
  id : int;
  name : string;
  score : float;
  flag : int;
  note : string option;
}

let row_jsont =
  Jsont.Object.map (fun id name score flag note ->
      { id; name; score; flag; note })
  |> Jsont.Object.mem "id" Jsont.int ~enc:(fun r -> r.id)
  |> Jsont.Object.mem "name" Jsont.string ~enc:(fun r -> r.name)
  |> Jsont.Object.mem "score" Jsont.number ~enc:(fun r -> r.score)
  |> Jsont.Object.mem "flag" Jsont.int ~enc:(fun r -> r.flag)
  |> Jsont.Object.mem "note" (Jsont.option Jsont.string) ~enc:(fun r -> r.note)
  |> Jsont.Object.finish

let count_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "n" Jsont.int ~enc:Fun.id
  |> Jsont.Object.finish

module Make (D : Cloudflare_d1.S) = struct
  module Io = D.Io

  let ( let* ) = Io.bind

  let rec iter_s f = function
    | [] -> Io.return ()
    | x :: l -> Io.bind (f x) (fun () -> iter_s f l)

  let run db =
    Random.self_init ();
    let table = Printf.sprintf "ocaml_cloudflare_test_%08x" (Random.bits ()) in
    let buf = Buffer.create 512 in
    let line fmt =
      Printf.ksprintf (fun s -> Buffer.add_string buf (s ^ "\n")) fmt
    in
    let show r =
      Printf.sprintf "{id=%d; name=%S; score=%g; flag=%d; note=%s}" r.id r.name
        r.score r.flag
        (match r.note with Some n -> Printf.sprintf "%S" n | None -> "NULL")
    in
    let sql fmt = Printf.sprintf fmt table in
    let scenario () =
      let* _ =
        D.run db
          (sql
             "CREATE TABLE %s (id INTEGER PRIMARY KEY, name TEXT NOT NULL, \
              score REAL, flag INTEGER, note TEXT)")
      in
      let insert =
        sql "INSERT INTO %s (name, score, flag, note) VALUES (?, ?, ?, ?)"
      in
      let* m =
        D.run db insert
          ~params:[ Text "h\xc3\xa9llo"; Float 1.5; Bool true; Null ]
      in
      line "insert: changes %.0f, last_row_id %.0f" m.changes m.last_row_id;
      let* _ =
        D.run db insert
          ~params:[ Text "world"; Int 42; Bool false; Text "a note" ]
      in
      let* rows = D.all db row_jsont (sql "SELECT * FROM %s ORDER BY id") in
      line "all: %s" (String.concat ", " (List.map show rows));
      let* r =
        D.first db row_jsont
          (sql "SELECT * FROM %s WHERE name = ?")
          ~params:[ Text "world" ]
      in
      line "first world: %s" (match r with Some r -> show r | None -> "None");
      let* r =
        D.first db row_jsont
          (sql "SELECT * FROM %s WHERE name = ?")
          ~params:[ Text "nobody" ]
      in
      line "first nobody: %s"
        (match r with Some _ -> "Some?" | None -> "None");
      let* m = D.run db (sql "UPDATE %s SET score = score * 2") in
      line "update: changes %.0f" m.changes;
      let* ms =
        D.batch db
          [
            (insert, [ Text "b1"; Int 1; Bool true; Null ]);
            (insert, [ Text "b2"; Int 2; Bool false; Null ]);
          ]
      in
      line "batch: %d results, changes [%s]" (List.length ms)
        (String.concat ","
           (List.map
              (fun (m : Cloudflare_d1.meta) -> Printf.sprintf "%.0f" m.changes)
              ms));
      (* A failing batch leaves nothing behind. *)
      let* failed =
        Io.catch
          (fun () ->
            Io.map
              (fun _ -> "accepted?")
              (D.batch db
                 [
                   (insert, [ Text "b3"; Int 3; Bool true; Null ]);
                   (sql "INSERT INTO %s (nope) VALUES (1)", []);
                 ]))
          (function
            | Cloudflare_runtime.Error e ->
                Io.return
                  ("rejected: "
                  ^ Format.asprintf "%a" Cloudflare_runtime.pp_error e)
            | e -> Io.fail e)
      in
      line "failing batch: %s"
        (if String.length failed > 70 then String.sub failed 0 70 ^ "..."
         else failed);
      let* n = D.first db count_jsont (sql "SELECT count(*) AS n FROM %s") in
      line "rows: %s (b3 rolled back: %b)"
        (match n with Some n -> string_of_int n | None -> "?")
        (n = Some 4);
      let* err =
        Io.catch
          (fun () -> Io.map (fun _ -> "no error?") (D.run db "SELEC oops"))
          (function
            | Cloudflare_runtime.Error _ -> Io.return "Cloudflare_runtime.Error"
            | e -> Io.fail e)
      in
      line "SQL syntax error: %s" err;
      let* _ = D.run db (sql "DROP TABLE %s") in
      line "dropped %s" table;
      Io.return ()
    in
    Io.map
      (fun () -> Buffer.contents buf)
      (Io.catch scenario (function
        | Cloudflare_runtime.Error e ->
            Io.return
              (line "ERROR: %s"
                 (Format.asprintf "%a" Cloudflare_runtime.pp_error e))
        | e -> Io.return (line "EXCEPTION: %s" (Printexc.to_string e))))
end
