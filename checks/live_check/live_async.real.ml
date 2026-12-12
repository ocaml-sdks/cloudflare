(* live_async ZONE ACCOUNT_ID BUCKET MIB: Cloudflare_async against the live
   API (the checks of live_eio.ml). *)
module R = Cloudflare_runtime
module Dns = Cloudflare_api_dns.Records
module Objects = Cloudflare_api_r2.Objects
open Live_common
open Async_kernel

let ( let* ) d f = Deferred.bind d ~f
let return = Deferred.return

let try_cf f =
  Deferred.map (Monitor.try_with ~extract_exn:true f) ~f:(function
    | Ok v -> Ok v
    | Error (R.Error e) -> Error e
    | Error e -> raise e)

let main () =
  let zone_name = Sys.argv.(1)
  and account_id = Sys.argv.(2)
  and bucket = Sys.argv.(3) in
  let mb = int_of_string Sys.argv.(4) in
  (* DNS *)
  let auth = R.Token (token "CLOUDFLARE_API_TOKEN_FILE" "api-token") in
  let* zones =
    Cloudflare_async.all
      (Cloudflare_async.Client.make auth)
      (Cloudflare_api_zones.list ~name:zone_name ())
  in
  let* () =
    match zones with
    | [] -> return (Printf.printf "no zone %s\n" zone_name)
    | zone :: _ ->
        Printf.printf "zone %s\n" zone.name;
        let* pages =
          Cloudflare_async.fold_pages
            (Cloudflare_async.Client.make auth)
            (fun n (p : _ R.page) ->
              List.iter (fun r -> Printf.printf "  %s\n" (describe r)) p.items;
              return (n + 1))
            0
            (Dns.list ~zone_id:zone.id ~per_page:2. ())
        in
        Printf.printf "(%d pages of 2)\n" pages;
        let* r =
          try_cf (fun () ->
              Cloudflare_async.run
                (Cloudflare_async.Client.make auth)
                (Dns.get ~zone_id:zone.id
                   ~dns_record_id:"00000000000000000000000000000000" ()))
        in
        return
          (Printf.printf "get missing record: %s\n"
             (match r with
             | Ok _ -> "unexpected success"
             | Error e -> Format.asprintf "%a" R.pp_error e))
  in
  (* TLS *)
  let* () =
    Deferred.List.iter ~how:`Sequential bad_hosts ~f:(fun host ->
        let* r =
          try_cf (fun () ->
              Cloudflare_async.run
                (Cloudflare_async.Client.with_ ~retry:Cloudflare_async.no_retry
                   (Cloudflare_async.Client.make ~base_url:("https://" ^ host)
                      (R.Token "not-a-token")))
                (Cloudflare_api_zones.list ()))
        in
        return (Printf.printf "TLS %-26s %s\n%!" host (tls_outcome_of r)))
  in
  (* R2 streaming *)
  let auth = R.Token (token "CLOUDFLARE_R2_TOKEN_FILE" "r2-token") in
  let n = mb * 1024 * 1024 in
  let* () =
    Deferred.List.iter ~how:`Sequential [ true; false ] ~f:(fun with_length ->
        let key =
          Printf.sprintf "ocaml-cloudflare-test/stream-async/%08x"
            (Random.bits ())
        in
        let gen = generator n in
        let source =
          Pipe.create_reader ~close_on_exception:true (fun w ->
              let rec loop () =
                match gen () with
                | None -> return ()
                | Some s ->
                    let* () = Pipe.write w s in
                    loop ()
              in
              loop ())
        in
        let t0 = Unix.gettimeofday () in
        let r2 =
          Cloudflare_r2_async.v ~account_id ~bucket
            (Cloudflare_async.Client.make auth)
        in
        let* () =
          Cloudflare_r2_async.put_stream
            ?length:(if with_length then Some n else None)
            r2 key source
        in
        let t1 = Unix.gettimeofday () in
        let* d = Cloudflare_r2_async.get_stream r2 key in
        let d =
          match d with Some (_, d) -> d | None -> failwith "object not found"
        in
        let* got = Pipe.fold_without_pushback d.body ~init:start ~f:add in
        let* transfer = d.transfer in
        let t2 = Unix.gettimeofday () in
        let* () = Cloudflare_r2_async.delete r2 key in
        return
          (Printf.printf "R2 %d MiB %s length: %s%s (up %.1fs, down %.1fs)\n%!"
             mb
             (if with_length then "with" else "without")
             (verdict ~n ~expected:(gen_sum n) got)
             (match transfer with
             | Ok () -> ""
             | Error e -> Format.asprintf " (transfer: %a)" R.pp_error e)
             (t1 -. t0) (t2 -. t1)))
  in
  (* A 2 s idle timeout: the body is sent (it keeps moving), but R2 then
     takes longer than that to answer, so the upload times out. *)
  let key =
    Printf.sprintf "ocaml-cloudflare-test/stream-async/%08x" (Random.bits ())
  in
  let gen = generator n in
  let source =
    Pipe.create_reader ~close_on_exception:true (fun w ->
        let rec loop () =
          match gen () with
          | None -> return ()
          | Some s ->
              let* () = Pipe.write w s in
              loop ()
        in
        loop ())
  in
  let t0 = Unix.gettimeofday () in
  let* r =
    try_cf (fun () ->
        Cloudflare_async.upload ~length:n
          (Cloudflare_async.Client.with_ ~timeout:2.
             (Cloudflare_async.Client.make auth))
          source
          (Objects.put ~account_id ~bucket_name:bucket ~object_key:key ~body:""
             ()))
  in
  Printf.printf "R2 %d MiB upload, idle timeout 2s: %s (%.1fs)\n%!" mb
    (match r with
    | Ok _ -> "NOT TIMED OUT"
    | Error e -> Format.asprintf "%a" R.pp_error e)
    (Unix.gettimeofday () -. t0);
  let* _ =
    try_cf (fun () ->
        Cloudflare_async.run
          (Cloudflare_async.Client.make auth)
          (Objects.delete ~account_id ~bucket_name:bucket ~object_key:key ()))
  in
  return (Printf.printf "peak memory: %d MiB\n" (peak_kib () / 1024))

let () = Async_unix.Thread_safe.block_on_async_exn main
