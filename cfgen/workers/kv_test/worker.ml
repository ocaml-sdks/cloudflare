(* Exercise the KV binding in workerd; prints one line per check. *)

let ( let* ) f k = Fut.bind f (function Ok v -> k v | Error e -> Fut.return (Error e))
let lines = Buffer.create 1024
let say fmt = Printf.ksprintf (fun s -> Buffer.add_string lines (s ^ "\n")) fmt
let show_opt f = function None -> "None" | Some v -> "Some " ^ f v

type doc = { a : int; b : string list }

let doc_jsont =
  Jsont.Object.map (fun a b -> { a; b })
  |> Jsont.Object.mem "a" Jsont.int ~enc:(fun d -> d.a)
  |> Jsont.Object.mem "b" (Jsont.list Jsont.string) ~enc:(fun d -> d.b)
  |> Jsont.Object.finish

let all_bytes = String.init 256 Char.chr

let rec list_all kv ?cursor acc pages =
  let* r = Kv.list ~prefix:"p/" ~limit:2 ?cursor kv in
  let acc = acc @ List.map (fun (k : Kv.key) -> k.name) r.keys in
  if r.list_complete then Fut.return (Ok (acc, pages + 1)) else list_all kv ?cursor:r.cursor acc (pages + 1)

let run kv =
  let now = Jv.to_float (Jv.call (Jv.get Jv.global "Date") "now" [||]) /. 1000. in
  say "max_int = %d; now = %.0f s (%s max_int)" max_int now (if now > float max_int then ">" else "<=");
  let* () =
    Kv.put ~expiration:(now +. 3600.) ~metadata:(Jv.obj [| ("v", Jv.of_int 1) |]) kv "greeting" (`Text "h\xc3\xa9llo")
  in
  let* v = Kv.get_text kv "greeting" in
  say "get_text greeting = %s" (show_opt (Printf.sprintf "%S") v);
  let* m = Kv.get_text_with_metadata kv "greeting" in
  say "get_text_with_metadata: value %s, metadata.v = %s" (show_opt Fun.id m.value)
    (show_opt (fun j -> string_of_int (Jv.to_int (Jv.get j "v"))) m.metadata);
  let* l = Kv.list ~prefix:"greeting" kv in
  say "list greeting: expiration %s (expected %.0f)"
    (String.concat "," (List.map (fun (k : Kv.key) -> show_opt (Printf.sprintf "%.0f") k.expiration) l.keys))
    (now +. 3600.);
  let* () = Kv.put kv "doc" (`Text {|{"a":42,"b":["x","y"]}|}) in
  let* d = Kv.get_json kv doc_jsont "doc" in
  say "get_json doc = %s" (show_opt (fun d -> Printf.sprintf "{a=%d; b=[%s]}" d.a (String.concat ";" d.b)) d);
  let* () = Kv.put kv "bin" (`Bytes all_bytes) in
  let* b = Kv.get_bytes kv "bin" in
  say "get_bytes bin: %s" (match b with Some s when s = all_bytes -> "all 256 bytes intact" | Some s -> Printf.sprintf "MISMATCH (%d bytes)" (String.length s) | None -> "None");
  let* many = Kv.get_texts kv [ "greeting"; "missing"; "doc" ] in
  say "get_texts: %s" (String.concat ", " (List.map (fun (k, v) -> k ^ "=" ^ show_opt (fun s -> string_of_int (String.length s) ^ " chars") v) many));
  let* missing = Kv.get_text kv "missing" in
  say "get_text missing = %s" (show_opt Fun.id missing);
  let rec put_many i = if i > 5 then Fut.return (Ok ()) else let* () = Kv.put kv (Printf.sprintf "p/%d" i) (`Text "x") in put_many (i + 1) in
  let* () = put_many 1 in
  let* names, pages = list_all kv [] 0 in
  say "list p/ by 2: %s in %d pages" (String.concat "," names) pages;
  let* () = Kv.delete kv "greeting" in
  let* v = Kv.get_text kv "greeting" in
  say "after delete: %s" (show_opt Fun.id v);
  Fut.return (Ok ())

let handle _req env _ctx =
  Buffer.clear lines;
  let kv = Kv.of_jv (Jv.get env "KV") in
  let res =
    Fut.map
      (fun r ->
        (match r with Ok () -> say "done" | Error e -> say "ERROR: %s" (Jstr.to_string (Jv.Error.message e)));
        Ok (Brr_io.Fetch.Response.v ~body:(Brr_io.Fetch.Body.of_jstr (Jstr.v (Buffer.contents lines))) ()))
      (run kv)
  in
  Fut.to_promise ~ok:Brr_io.Fetch.Response.to_jv res

let () =
  ignore (Jv.call Jv.global "__ocaml_register" [| Jv.obj [| ("fetch", Jv.callback ~arity:3 handle) |] |])
