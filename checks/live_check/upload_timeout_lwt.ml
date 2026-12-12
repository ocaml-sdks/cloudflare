(* upload_timeout_lwt ACCOUNT_ID BUCKET MIB: the upload timeout of
   Cloudflare_lwt (curl backend), as in live_eio.ml. *)
module R = Cloudflare_runtime
module Objects = Cloudflare_api_r2.Objects
open Live_common

let () =
  let account_id = Sys.argv.(1)
  and bucket = Sys.argv.(2)
  and mb = int_of_string Sys.argv.(3) in
  let auth = R.Token (token "CLOUDFLARE_R2_TOKEN_FILE" "r2-token") in
  let n = mb * 1024 * 1024 in
  let key =
    Printf.sprintf "ocaml-cloudflare-test/stream-lwt/%08x" (Random.bits ())
  in
  let gen = generator n in
  let t0 = Unix.gettimeofday () in
  let r =
    try
      ignore
        (Lwt_main.run
           (Cloudflare_lwt.upload ~length:n
              (Cloudflare_lwt.Client.with_ ~timeout:2.
                 (Cloudflare_lwt.Client.make auth))
              (Lwt_stream.from_direct gen)
              (Objects.put ~account_id ~bucket_name:bucket ~object_key:key
                 ~body:"" ())));
      "NOT TIMED OUT"
    with R.Error e -> Format.asprintf "%a" R.pp_error e
  in
  Printf.printf "R2 %d MiB upload, idle timeout 2s: %s (%.1fs)\n%!" mb r
    (Unix.gettimeofday () -. t0);
  ignore
    (try
       Some
         (Lwt_main.run
            (Cloudflare_lwt.run
               (Cloudflare_lwt.Client.make auth)
               (Objects.delete ~account_id ~bucket_name:bucket ~object_key:key
                  ())))
     with R.Error _ -> None)
