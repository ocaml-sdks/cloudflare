(* What Cloudflare_worker.R2 has beyond Cloudflare_r2.S, one line per check, against
   the bucket Env.bucket (local in wrangler dev). Objects live under
   r2-extra/ and are deleted at the end. Lines are the same from one run
   to the next (no ids or times), to compare js and wasm.

   Lines starting with "probe" report what R2 (or its local simulation)
   did, where it is not specified by the binding. *)
open Cloudflare_worker
module R = Cloudflare_worker.R2
module M = Cloudflare_worker.R2.Multipart

let ( let* ) = Lwt.bind

let now () =
  Js_of_ocaml.(
    Js.float_of_number
      (Js.Unsafe.meth_call (Js.Unsafe.get Js.Unsafe.global "Date") "now" [||]))

(* Ok, or the message of a Cloudflare_runtime.Error; any other exception is
   a failure of the binding. *)
let attempt f =
  Lwt.catch
    (fun () -> Lwt.map Result.ok (f ()))
    (function
      | Cloudflare_runtime.Error e ->
          (* The first line: checksum errors go on with the digests. *)
          let m = Format.asprintf "%a" Cloudflare_runtime.pp_error e in
          Lwt.return (Error (List.hd (String.split_on_char '\n' m)))
      | e ->
          Lwt.return
            (Error ("NOT A Cloudflare_runtime.Error: " ^ Printexc.to_string e)))

let rejected = function Ok _ -> "accepted" | Error m -> "rejected (" ^ m ^ ")"
let k s = "r2-extra/" ^ s
let content = "hello, checksums"

(* Digests of [content], and of other content of the same length, from
   md5sum, sha1sum, ... *)
let digests =
  [
    ( "md5",
      (fun v -> R.Md5 v),
      "a5e424bfc17932b25b72c40b41f7688e",
      "0c84751f0ca9c6886bb09f2dd1a66faa",
      fun (c : R.checksums) -> c.md5 );
    ( "sha1",
      (fun v -> R.Sha1 v),
      "52f6826d0357b9fb94f7831c4f1b34faaef633f0",
      "fc436fef492fd917ec8ffae16c74013d8181af95",
      fun c -> c.sha1 );
    ( "sha256",
      (fun v -> R.Sha256 v),
      "6f675aaeb41b223c74b3b6c361f4fb71ca3e9810e5a61bc196968ccd31d7a91e",
      "923b805711041e23a99f07e146591c500261d1c289f62a9d39f8581ceb8a10ca",
      fun c -> c.sha256 );
    ( "sha384",
      (fun v -> R.Sha384 v),
      "52d6b4e46535e43debcc804455cee2b13364bcf8669efe48d5757bb7900132af9de0d0e598afe1994fc957664f26476e",
      "a5075750d6f959f5ead65afd697b0fc9ef92124a853d787732bcbba2da0eb554c33d57bcea1531904cad55b601884a8e",
      fun c -> c.sha384 );
    ( "sha512",
      (fun v -> R.Sha512 v),
      "02dbbdab3807f1a9bc0b4adb065b7fbbbe3fcd7114be35f7c199624fa9fb9205b3dda73fb851580b49a6c1a54062f2e52912d9f6993af0091f117a4cac487565",
      "c833689e4ebb7aaf70ac7303ba50068a852f75b116fdd161448f118cd1cd919adb75e177aac2645dda08691fac52a63d6eebade1ad635056b4d798b6fbe7e820",
      fun c -> c.sha512 );
  ]

let show_range = function
  | None -> "none"
  | Some (R.Bytes { offset; length }) ->
      Printf.sprintf "offset %.0f length %s" offset
        (match length with Some l -> Printf.sprintf "%.0f" l | None -> "-")
  | Some (R.Suffix n) -> Printf.sprintf "suffix %.0f" n

let show_read show = function
  | R.Body (i, b) ->
      Printf.sprintf "body %s (range %s)" (show b) (show_range i.range)
  | R.Precondition_failed _ -> "precondition failed"
  | R.Missing -> "missing"

let show_opt = function Some s -> s | None -> "-"

let names l =
  String.concat ","
    (List.filter_map (fun (n, v) -> Option.map (fun _ -> n) v) l)

let checksum_names (c : R.checksums) =
  names
    [
      ("md5", c.md5);
      ("sha1", c.sha1);
      ("sha256", c.sha256);
      ("sha384", c.sha384);
      ("sha512", c.sha512);
    ]

let rec iter_s f = function
  | [] -> Lwt.return ()
  | x :: l -> Lwt.bind (f x) (fun () -> iter_s f l)

let scenario b add =
  let line fmt = Printf.ksprintf add fmt in
  let read = show_read (Printf.sprintf "%S") in
  (* Details *)
  let expiry = 1893456000000. (* 2030-01-01 *) in
  let* r =
    R.put_object b (k "obj")
      ~http_metadata:
        (R.http_metadata ~content_type:"text/plain" ~content_language:"en"
           ~content_disposition:"inline" ~content_encoding:"identity"
           ~cache_control:"max-age=60" ~cache_expiry:expiry ())
      ~custom_metadata:[ ("owner", "ocaml"); ("purpose", "test") ]
      content
  in
  let i = Option.get r in
  line
    "put_object: key %s, size %.0f, etag = md5 %b, http_etag quoted %b, \
     version set %b, storage class %S"
    (String.sub i.key 9 (String.length i.key - 9))
    i.size
    (Some i.etag = i.checksums.md5)
    (i.http_etag = "\"" ^ i.etag ^ "\"")
    (i.version <> "") i.storage_class;
  line "put_object: uploaded within a minute %b, checksums [%s]"
    (Float.abs (now () -. i.uploaded) < 60_000.)
    (checksum_names i.checksums);
  let m = i.http_metadata in
  line
    "put_object: http metadata type %s, language %s, disposition %s, encoding \
     %s, cache %s, expiry ok %b"
    (show_opt m.content_type)
    (show_opt m.content_language)
    (show_opt m.content_disposition)
    (show_opt m.content_encoding)
    (show_opt m.cache_control)
    (m.cache_expiry = Some expiry);
  line "put_object: custom metadata %s"
    (String.concat ","
       (List.map
          (fun (k, v) -> k ^ "=" ^ v)
          (List.sort compare i.custom_metadata)));
  let* h = R.head_object b (k "obj") in
  line
    "head_object: same as put_object's result, but for the range %b (range %s)"
    (Option.map (fun (h : R.object_info) -> { h with range = None }) h = Some i)
    (show_range (Option.bind h (fun h -> h.range)));
  let* h = R.head_object b (k "missing") in
  line "head_object missing: %s" (if h = None then "None" else "Some?");
  line "to_info: %b"
    (R.to_info i
    = {
        Cloudflare_r2.key = k "obj";
        size = 16.;
        etag = i.etag;
        content_type = Some "text/plain";
      });
  (* Ranges *)
  let* g =
    R.get_object b (k "obj") ~range:(R.Bytes { offset = 7.; length = Some 5. })
  in
  line "range offset 7 length 5: %s" (read g);
  let* g =
    R.get_object b (k "obj") ~range:(R.Bytes { offset = 7.; length = None })
  in
  line "range offset 7: %s" (read g);
  let* g = R.get_object b (k "obj") ~range:(R.Suffix 4.) in
  line "range suffix 4: %s" (read g);
  let* g = R.get_object b (k "obj") in
  line "no range: %s, size %.0f" (read g)
    (match g with R.Body (i, _) -> i.size | _ -> -1.);
  let* g =
    attempt (fun () ->
        R.get_object b (k "obj")
          ~range:(R.Bytes { offset = 100.; length = Some 5. }))
  in
  line "probe range past the end: %s"
    (match g with Ok g -> read g | Error m -> "rejected (" ^ m ^ ")");
  let* g =
    R.get_object_stream b (k "obj")
      ~range:(R.Bytes { offset = 0.; length = Some 5. })
  in
  let* s =
    match g with
    | R.Body (_, s) -> Cloudflare_stream.to_string s
    | _ -> Lwt.return "?"
  in
  line "get_object_stream range offset 0 length 5: %S" s;
  (* Conditional reads *)
  let day = 86_400_000. in
  let cond name c =
    let* g = R.get_object b (k "obj") ~only_if:c in
    line "get only_if %s: %s" name (read g);
    Lwt.return ()
  in
  let* () =
    cond "etag_matches (its etag)" (R.conditional ~etag_matches:i.etag ())
  in
  let* () =
    cond "etag_matches (other)"
      (R.conditional ~etag_matches:"0123456789abcdef0123456789abcdef" ())
  in
  let* () =
    cond "etag_does_not_match (its etag)"
      (R.conditional ~etag_does_not_match:i.etag ())
  in
  let* () =
    cond "etag_does_not_match (other)"
      (R.conditional ~etag_does_not_match:"0123456789abcdef0123456789abcdef" ())
  in
  let* () =
    cond "uploaded_before (a day before)"
      (R.conditional ~uploaded_before:(i.uploaded -. day) ())
  in
  let* () =
    cond "uploaded_before (a day after)"
      (R.conditional ~uploaded_before:(i.uploaded +. day) ())
  in
  let* () =
    cond "uploaded_after (a day before)"
      (R.conditional ~uploaded_after:(i.uploaded -. day) ())
  in
  let* () =
    cond "uploaded_after (a day after)"
      (R.conditional ~uploaded_after:(i.uploaded +. day) ())
  in
  let* () =
    cond "uploaded_after (a day after, seconds granularity)"
      (R.conditional ~uploaded_after:(i.uploaded +. day)
         ~seconds_granularity:true ())
  in
  let* () =
    cond "probe etag_matches \"*\"" (R.conditional ~etag_matches:"*" ())
  in
  let* g =
    R.get_object b (k "missing")
      ~only_if:(R.conditional ~etag_matches:i.etag ())
  in
  line "get only_if, missing object: %s" (read g);
  let* g =
    R.get_object_stream b (k "obj")
      ~only_if:(R.conditional ~etag_does_not_match:i.etag ())
  in
  line "get_object_stream only_if etag_does_not_match (its etag): %s"
    (show_read (fun _ -> "stream") g);
  (* Conditional writes *)
  let body () =
    let* g = R.get_object b (k "obj") in
    Lwt.return (match g with R.Body (_, s) -> s | _ -> "?")
  in
  let cput name c v =
    let* r = R.put_object b (k "obj") ~only_if:c v in
    let* s = body () in
    line "put only_if %s: %s, now %S" name
      (if r = None then "None" else "stored")
      s;
    Lwt.return r
  in
  let* _ =
    cput "etag_matches (other)"
      (R.conditional ~etag_matches:"0123456789abcdef0123456789abcdef" ())
      "v2"
  in
  let* r =
    cput "etag_matches (its etag)" (R.conditional ~etag_matches:i.etag ()) "v2"
  in
  let i2 = Option.get r in
  let* _ =
    cput "etag_does_not_match (its etag)"
      (R.conditional ~etag_does_not_match:i2.etag ())
      "v3"
  in
  let* _ =
    cput "uploaded_before (a day before)"
      (R.conditional ~uploaded_before:(i2.uploaded -. day) ())
      "v3"
  in
  let* _ =
    cput "uploaded_after (a day after)"
      (R.conditional ~uploaded_after:(i2.uploaded +. day) ())
      "v3"
  in
  let* _ =
    cput "uploaded_after (a day before)"
      (R.conditional ~uploaded_after:(i2.uploaded -. day) ())
      "v3"
  in
  let* _ =
    cput "probe etag_does_not_match \"*\""
      (R.conditional ~etag_does_not_match:"*" ())
      "v4"
  in
  let* r =
    R.put_object b (k "new")
      ~only_if:(R.conditional ~etag_matches:i.etag ())
      "x"
  in
  let* h = R.head_object b (k "new") in
  line "put only_if etag_matches on a missing object: %s, exists %b"
    (if r = None then "None" else "stored")
    (h <> None);
  (* Checksums *)
  let* () =
    iter_s
      (fun (name, c, right, wrong, get) ->
        let key = k ("sum-" ^ name) in
        let* r =
          attempt (fun () -> R.put_object b key ~checksum:(c right) content)
        in
        line "checksum %s right: %s" name
          (match r with
          | Ok (Some i) ->
              Printf.sprintf "accepted, stored %s %b, checksums [%s]" name
                (get i.checksums = Some right)
                (checksum_names i.checksums)
          | Ok None -> "None?"
          | Error m -> "rejected (" ^ m ^ ")");
        let* r =
          attempt (fun () ->
              R.put_object b key ~checksum:(c wrong) "other content!!!")
        in
        let* g = R.get_object b key in
        line "checksum %s wrong: %s, object still %s" name (rejected r) (read g);
        R.delete b key)
      digests
  in
  let* r =
    attempt (fun () ->
        R.put_object b (k "sum-bad") ~checksum:(R.Sha256 "zz") content)
  in
  line "probe malformed checksum: %s" (rejected r);
  let* r =
    attempt (fun () ->
        R.put_object_stream b (k "sum-stream") ~length:16.
          ~checksum:(R.Md5 "a5e424bfc17932b25b72c40b41f7688e")
          (Cloudflare_stream.of_chunks
             (let sent = ref false in
              fun () ->
                if !sent then Lwt.return None
                else (
                  sent := true;
                  Lwt.return (Some content)))))
  in
  line "put_object_stream with length and md5: %s"
    (match r with
    | Ok (Some i) -> Printf.sprintf "stored, size %.0f" i.size
    | Ok None -> "None?"
    | Error m -> "rejected (" ^ m ^ ")");
  let* r =
    attempt (fun () ->
        R.put_object_stream b (k "sum-stream")
          ~checksum:(R.Md5 "0c84751f0ca9c6886bb09f2dd1a66faa")
          (Cloudflare_stream.of_string content)
          ~length:16.)
  in
  line "put_object_stream wrong md5: %s" (rejected r);
  let* r =
    attempt (fun () ->
        R.put_object b (k "ia") ~storage_class:"InfrequentAccess" "x")
  in
  line "probe storage class InfrequentAccess: %s"
    (match r with
    | Ok (Some i) -> Printf.sprintf "stored as %S" i.storage_class
    | Ok None -> "None?"
    | Error m -> "rejected (" ^ m ^ ")");
  (* Multipart: a 5 MiB part, the upload resumed by key and id, a small last
     part (from a stream). *)
  let mib5 = 5 * 1024 * 1024 in
  let part1 = String.init mib5 (fun i -> Char.chr (i mod 251)) in
  let part2 = String.init 1000 (fun i -> Char.chr ((i mod 13) + 65)) in
  let whole = part1 ^ part2 in
  let* u =
    M.create b (k "big")
      ~http_metadata:
        (R.http_metadata ~content_type:"application/octet-stream" ())
      ~custom_metadata:[ ("parts", "2") ]
  in
  line "multipart create: key %b, upload id set %b"
    (M.key u = k "big")
    (M.upload_id u <> "");
  let* p1 = M.upload_part u 1 part1 in
  line "multipart upload_part 1 (5 MiB): part number %d, etag set %b"
    p1.part_number (p1.etag <> "");
  let u' = M.resume b (k "big") (M.upload_id u) in
  line "multipart resume: same id %b" (M.upload_id u' = M.upload_id u);
  let* p2 =
    M.upload_part_stream u' 2 (Cloudflare_stream.of_string part2) ~length:1000.
  in
  line "multipart upload_part_stream 2 (1000 bytes): part number %d"
    p2.part_number;
  let* i = M.complete u' [ p1; p2 ] in
  line
    "multipart complete: size %.0f, type %s, custom metadata %s, checksums \
     [%s], etag ends with -2 %b"
    i.size
    (show_opt i.http_metadata.content_type)
    (String.concat "," (List.map (fun (k, v) -> k ^ "=" ^ v) i.custom_metadata))
    (checksum_names i.checksums)
    (String.ends_with ~suffix:"-2" i.etag);
  let* g = R.get_object b (k "big") in
  line "multipart object: content intact %b"
    (match g with R.Body (_, s) -> s = whole | _ -> false);
  let* g =
    R.get_object b (k "big")
      ~range:(R.Bytes { offset = float (mib5 - 10); length = Some 20. })
  in
  line "multipart object, range across the parts: %b (range %s)"
    (match g with
    | R.Body (_, s) -> s = String.sub whole (mib5 - 10) 20
    | _ -> false)
    (match g with R.Body (i, _) -> show_range i.range | _ -> "?");
  let* g = R.get_object b (k "big") ~range:(R.Suffix 1500.) in
  line "multipart object, suffix 1500: %b"
    (match g with
    | R.Body (_, s) -> s = String.sub whole (String.length whole - 1500) 1500
    | _ -> false);
  (* Multipart: small non-last parts. *)
  let* u = M.create b (k "small-parts") in
  let* r =
    attempt (fun () ->
        let* p1 = M.upload_part u 1 "first part" in
        let* p2 = M.upload_part u 2 "second part" in
        M.complete u [ p1; p2 ])
  in
  line "probe multipart with a 10-byte first part: %s"
    (match r with
    | Ok i -> Printf.sprintf "accepted, size %.0f" i.size
    | Error m -> "rejected (" ^ m ^ ")");
  let* _ = attempt (fun () -> M.abort u) in
  (* Multipart: abort *)
  let* u = M.create b (k "aborted") in
  let* p1 = M.upload_part u 1 "part" in
  let* () = M.abort u in
  line "multipart abort: done";
  let* r = attempt (fun () -> M.upload_part u 2 "more") in
  line "upload_part after abort: %s" (rejected r);
  let* r = attempt (fun () -> M.complete u [ p1 ]) in
  line "complete after abort: %s" (rejected r);
  let* h = R.head_object b (k "aborted") in
  line "aborted object exists: %b" (h <> None);
  let* r =
    attempt (fun () ->
        M.upload_part (M.resume b (k "bogus") "not-an-upload-id") 1 "x")
  in
  line "upload_part with a bogus upload id: %s" (rejected r);
  Lwt.return ()

let cleanup b =
  let* p = R.list ~prefix:"r2-extra/" b in
  iter_s (fun (i : Cloudflare_r2.info) -> R.delete b i.key) p.objects

let fetch _req env _ctx =
  let b = Env.bucket env in
  let buf = Buffer.create 4096 in
  let add s = Buffer.add_string buf (s ^ "\n") in
  let line fmt = Printf.ksprintf add fmt in
  let* () = cleanup b in
  let* r = attempt (fun () -> scenario b add) in
  (match r with Ok () -> () | Error m -> line "ERROR: %s" m);
  let* () = cleanup b in
  let* p = R.list ~prefix:"r2-extra/" b in
  line "after cleanup: %d objects" (List.length p.objects);
  Lwt.return (Response.text (Buffer.contents buf))

let () = run ~fetch ()
