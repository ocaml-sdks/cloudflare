(* r2_copy: copy a file to or from an R2 bucket through the REST API, with
   Lwt, streaming it: the file is never held in memory, whatever its size.

     r2_copy put FILE KEY    upload FILE as object KEY
     r2_copy get KEY FILE    download object KEY to FILE

   The bucket: CLOUDFLARE_ACCOUNT_ID and R2_BUCKET. Credentials from the
   environment: CLOUDFLARE_API_TOKEN (Workers R2 Storage: Edit), or the
   other variables of Cloudflare_lwt.Client.from_env. *)

open Lwt.Syntax
module R2 = Cloudflare_services_lwt.R2

let chunk_size = 1 lsl 20

(* The file's contents, as a stream of chunks. *)
let read_chunks ic =
  Lwt_stream.from (fun () ->
      let+ s = Lwt_io.read ~count:chunk_size ic in
      if s = "" then None else Some s)

let put bucket file key =
  let* size =
    Lwt.map
      (fun (s : Lwt_unix.LargeFile.stats) -> s.st_size)
      (Lwt_unix.LargeFile.stat file)
  in
  let* () =
    Lwt_io.with_file ~mode:Input file (fun ic ->
        R2.put_stream ~length:(Int64.to_int size) bucket key (read_chunks ic))
  in
  Lwt_io.printf "%s -> %s (%Ld bytes)\n" file key size

let get bucket key file =
  let* o = R2.get_stream bucket key in
  match o with
  | None ->
      let* () = Lwt_io.eprintf "%s: no such object\n" key in
      exit 1
  | Some (info, (d : Cloudflare_lwt.download)) ->
      let tmp = Printf.sprintf "%s.%d.tmp" file (Unix.getpid ()) in
      let* () =
        Lwt.catch
          (fun () ->
            let* () =
              Lwt_io.with_file ~mode:Output tmp (fun oc ->
                  Lwt_stream.iter_s (Lwt_io.write oc) d.body)
            in
            Lwt_unix.rename tmp file)
          (fun exn ->
            (* Give up on the download at once (e.g. the disk is full). *)
            d.close ();
            let* () =
              Lwt.catch
                (fun () -> Lwt_unix.unlink tmp)
                (fun _ -> Lwt.return_unit)
            in
            Lwt.fail exn)
      in
      Lwt_io.printf "%s -> %s (%.0f bytes)\n" key file info.size

let () =
  let getenv v =
    match Sys.getenv_opt v with Some s -> s | None -> failwith ("set " ^ v)
  in
  let bucket () =
    R2.v
      ~account_id:(getenv "CLOUDFLARE_ACCOUNT_ID")
      ~bucket:(getenv "R2_BUCKET")
      (Cloudflare_lwt.Client.from_env ~user_agent:"r2-copy/1.0" ())
  in
  let run m =
    try Lwt_main.run m
    with Cloudflare_runtime.Error e ->
      Format.eprintf "r2_copy: %a@." Cloudflare_runtime.pp_error e;
      exit 1
  in
  match Array.to_list Sys.argv with
  | [ _; "put"; file; key ] -> run (put (bucket ()) file key)
  | [ _; "get"; key; file ] -> run (get (bucket ()) key file)
  | _ ->
      prerr_endline "usage: r2_copy put FILE KEY | r2_copy get KEY FILE";
      exit 2
