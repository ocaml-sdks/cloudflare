(* Stream an object through R2's REST API: upload N MiB generated in 64 KiB
   chunks, download it chunk by chunk (count, Adler-32), delete it. *)

let ( let* ) = Lwt.bind
let chunk = 65536

(* The n bytes of a fixed pattern, in 64 KiB chunks. *)
let generated n =
  let pos = ref 0 in
  Lwt_stream.from (fun () ->
      if !pos >= n then Lwt.return None
      else
        let len = min chunk (n - !pos) in
        let start = !pos in
        pos := !pos + len;
        Lwt.return
          (Some (String.init len (fun i -> Char.chr ((start + i) mod 251)))))

(* Adler-32 in Int32 (wasm_of_ocaml ints have 31 bits). *)
let adler (a, b) s =
  let a = ref a and b = ref b in
  String.iter
    (fun c ->
      a := (!a + Char.code c) mod 65521;
      b := (!b + !a) mod 65521)
    s;
  (!a, !b)

let adler_hex (a, b) =
  Printf.sprintf "%08lx"
    (Int32.logor (Int32.shift_left (Int32.of_int b) 16) (Int32.of_int a))

let run ~mb ~with_length bucket =
  Random.self_init ();
  let n = mb * 1024 * 1024 in
  let key =
    Printf.sprintf "ocaml-cloudflare-test/stream-rest/%08x" (Random.bits ())
  in
  let expected = ref (1, 0) in
  let source =
    Lwt_stream.map
      (fun c ->
        expected := adler !expected c;
        c)
      (generated n)
  in
  let report = Buffer.create 256 in
  let line fmt =
    Printf.ksprintf (fun s -> Buffer.add_string report (s ^ "\n")) fmt
  in
  Lwt.catch
    (fun () ->
      let* () =
        Cloudflare_r2_lwt.put_stream
          ?length:(if with_length then Some n else None)
          bucket key source
      in
      line "uploaded %d MiB (%s Content-Length)" mb
        (if with_length then "with" else "without");
      let* got = Cloudflare_r2_lwt.get_stream bucket key in
      let* () =
        match got with
        | None -> Lwt.return (line "download: object not found")
        | Some (info, d) ->
            let* bytes, chunks, sum =
              Lwt_stream.fold
                (fun c (n, k, ab) -> (n + String.length c, k + 1, adler ab c))
                d.body
                (0, 0, (1, 0))
            in
            Lwt.return
              (line
                 "downloaded %d bytes in %d chunks (size header %.0f): adler32 \
                  %s, expected %s: %s"
                 bytes chunks info.size (adler_hex sum) (adler_hex !expected)
                 (if sum = !expected && bytes = n then "OK" else "MISMATCH"))
      in
      let* () = Cloudflare_r2_lwt.delete bucket key in
      Lwt.return (Buffer.contents report))
    (fun e ->
      let* () =
        Lwt.catch
          (fun () -> Cloudflare_r2_lwt.delete bucket key)
          (fun _ -> Lwt.return ())
      in
      Lwt.return
        (Buffer.contents report ^ "ERROR: " ^ Printexc.to_string e ^ "\n"))
