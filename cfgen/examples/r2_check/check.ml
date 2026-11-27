(* One R2 scenario, written once against Cloudflare_r2.S. Objects live
   under a fresh prefix and are deleted at the end. *)

let ( let* ) = Lwt.bind

module Make (B : Cloudflare_r2.S) = struct
  let run ?prefix bucket =
    let prefix =
      match prefix with
      | Some p -> p
      | None -> Random.self_init (); Printf.sprintf "cfgen-test/%08x/" (Random.bits ())
    in
    let buf = Buffer.create 512 in
    let line fmt = Printf.ksprintf (fun s -> Buffer.add_string buf (s ^ "\n")) fmt in
    let k s = prefix ^ s in
    let show_info (i : Cloudflare_r2.info) =
      Printf.sprintf "size %.0f, type %s, etag %s" i.size (Option.value ~default:"-" i.content_type)
        (if String.length i.etag >= 8 then String.sub i.etag 0 8 ^ "..." else i.etag)
    in
    let all_bytes = String.init 256 Char.chr in
    let scenario () =
      let* () = B.put ~content_type:"text/plain; charset=utf-8" bucket (k "hello.txt") "h\xc3\xa9llo" in
      let* h = B.head bucket (k "hello.txt") in
      line "head hello.txt: %s" (match h with Some i -> show_info i | None -> "None");
      let* g = B.get bucket (k "hello.txt") in
      line "get hello.txt: %s" (match g with Some (i, body) -> Printf.sprintf "%S (%s)" body (show_info i) | None -> "None");
      let* () = B.put bucket (k "bytes.bin") all_bytes in
      let* g = B.get bucket (k "bytes.bin") in
      line "bytes.bin: %s"
        (match g with Some (_, b) when b = all_bytes -> "all 256 byte values intact" | Some (_, b) -> Printf.sprintf "MISMATCH (%d bytes)" (String.length b) | None -> "None");
      let* h = B.head bucket (k "missing") in
      let* g = B.get bucket (k "missing") in
      line "missing: head %s, get %s" (if h = None then "None" else "Some?") (if g = None then "None" else "Some?");
      let* () = Lwt_list.iter_s (fun n -> B.put bucket (k n) "x") [ "dir/a"; "dir/b"; "other/c" ] in
      let* p = B.list ~prefix ~delimiter:"/" bucket in
      let rel s = String.sub s (String.length prefix) (String.length s - String.length prefix) in
      line "list with delimiter: objects [%s], prefixes [%s]"
        (String.concat "," (List.map (fun (i : Cloudflare_r2.info) -> rel i.key) p.objects))
        (String.concat "," (List.map rel p.prefixes));
      let rec all acc cursor pages =
        let* p = B.list ~prefix ~limit:2 ?cursor bucket in
        let acc = acc @ p.objects in
        match p.cursor with Some c -> all acc (Some c) (pages + 1) | None -> Lwt.return (acc, pages + 1)
      in
      let* objects, pages = all [] None 0 in
      line "list by 2: %d objects in %d pages" (List.length objects) pages;
      let* () = Lwt_list.iter_s (fun (i : Cloudflare_r2.info) -> B.delete bucket i.key) objects in
      let* () = B.delete bucket (k "never-existed") in
      let* p = B.list ~prefix bucket in
      line "after deleting: %d objects left" (List.length p.objects);
      Lwt.return ()
    in
    Lwt.map
      (fun () -> Buffer.contents buf)
      (Lwt.catch scenario (function
        | Cloudflare_lwt.Error e -> Lwt.return (line "ERROR: %s" (Format.asprintf "%a" Cloudflare_runtime.pp_error e))
        | e -> Lwt.return (line "EXCEPTION: %s" (Printexc.to_string e))))
end
