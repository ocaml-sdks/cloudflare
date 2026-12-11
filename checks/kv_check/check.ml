(* One KV scenario, written once against Cloudflare_kv.S, for any
   implementation and I/O library (K.Io). All keys live under [prefix], and
   are deleted at the end. *)

module Make (K : Cloudflare_kv.S) = struct
  module Kv = Cloudflare_kv.Make (K)
  module Io = K.Io

  let ( let* ) = Io.bind

  let rec iter_s f = function
    | [] -> Io.return ()
    | x :: l -> Io.bind (f x) (fun () -> iter_s f l)

  type doc = { a : int; b : string list }

  let doc_jsont =
    Jsont.Object.map (fun a b -> { a; b })
    |> Jsont.Object.mem "a" Jsont.int ~enc:(fun d -> d.a)
    |> Jsont.Object.mem "b" (Jsont.list Jsont.string) ~enc:(fun d -> d.b)
    |> Jsont.Object.finish

  (* A fresh prefix per run: KV is eventually consistent, so reusing keys
     deleted by an earlier run could read stale values. *)
  let run ?prefix kv =
    let prefix =
      match prefix with
      | Some p -> p
      | None ->
          Random.self_init ();
          Printf.sprintf "ocaml-cloudflare-test/%08x/" (Random.bits ())
    in
    let b = Buffer.create 512 in
    let line fmt =
      Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt
    in
    let k s = prefix ^ s in
    let all_bytes = String.init 256 Char.chr in
    let scenario () =
      let* () = Kv.put kv (k "text") "h\xc3\xa9llo" in
      let* v = Kv.get kv (k "text") in
      line "get text: %s"
        (match v with Some s -> Printf.sprintf "%S" s | None -> "None");
      let meta = Cloudflare_kv.json_of_string {|{"v":1}|} in
      let* () =
        Kv.put ~metadata:meta ~expiration_ttl:3600 kv (k "meta") "with metadata"
      in
      let* m = Kv.get_with_metadata kv (k "meta") in
      line "get_with_metadata: %s"
        (match m with
        | Some (v, Some j) ->
            Printf.sprintf "%S, metadata %s" v (Cloudflare_kv.json_to_string j)
        | Some (v, None) -> Printf.sprintf "%S, no metadata" v
        | None -> "None");
      let* () = Kv.put kv (k "bytes") all_bytes in
      let* v = Kv.get kv (k "bytes") in
      line "bytes: %s"
        (match v with
        | Some s when s = all_bytes -> "all 256 byte values intact"
        | Some s -> Printf.sprintf "MISMATCH (%d bytes)" (String.length s)
        | None -> "None");
      let* v = Kv.get kv (k "missing") in
      line "missing key: %s" (match v with None -> "None" | Some _ -> "Some?");
      let* () =
        Kv.put_json kv doc_jsont (k "json") { a = 42; b = [ "x"; "y" ] }
      in
      let* d = Kv.get_json kv doc_jsont (k "json") in
      line "json: %s"
        (match d with
        | Some d -> Printf.sprintf "{a=%d; b=[%s]}" d.a (String.concat ";" d.b)
        | None -> "None");
      let* () =
        iter_s
          (fun i -> Kv.put kv (k (Printf.sprintf "p/%02d" i)) "x")
          (List.init 12 succ)
      in
      let* first = Kv.list ~prefix:(k "p/") ~limit:10 kv in
      let* second =
        Kv.list ~prefix:(k "p/") ~limit:10 ?cursor:first.cursor kv
      in
      let names (p : Cloudflare_kv.page) =
        List.map
          (fun (x : Cloudflare_kv.key) -> Filename.basename x.name)
          p.keys
      in
      line "list p/ limit 10: page 1 [%s], page 2 [%s] (cursor then %s)"
        (String.concat "," (names first))
        (String.concat "," (names second))
        (if second.cursor = None then "none" else "present");
      let* too_small =
        Io.catch
          (fun () -> Io.map (fun _ -> "accepted") (Kv.list ~limit:2 kv))
          (function
            | Invalid_argument _ -> Io.return "rejected" | e -> Io.fail e)
      in
      line "list ~limit:2: %s" too_small;
      let* n = Kv.fold_keys ~prefix kv (fun n _ -> Io.return (n + 1)) 0 in
      line "fold_keys over %s: %d keys" prefix n;
      let* names =
        Kv.fold_keys ~prefix kv
          (fun acc (x : Cloudflare_kv.key) -> Io.return (x.name :: acc))
          []
      in
      let* () = iter_s (Kv.delete kv) names in
      let* () = Kv.delete kv (k "never-existed") in
      let* v = Kv.get kv (k "text") in
      let* n = Kv.fold_keys ~prefix kv (fun n _ -> Io.return (n + 1)) 0 in
      (* KV is eventually consistent: through the REST API, a read right
         after a delete may still see the old value for a minute or so. *)
      line "after deleting: %d keys left; get text: %s" n
        (match v with
        | None -> "None"
        | Some _ -> "still visible (eventual consistency)");
      Io.return ()
    in
    Io.map
      (fun () -> Buffer.contents b)
      (Io.catch scenario (function
        | Cloudflare_runtime.Error e ->
            Io.return
              (line "ERROR: %s"
                 (Format.asprintf "%a" Cloudflare_runtime.pp_error e))
        | e -> Io.return (line "EXCEPTION: %s" (Printexc.to_string e))))
end
