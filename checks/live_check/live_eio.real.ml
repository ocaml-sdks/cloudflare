(* live_eio ZONE ACCOUNT_ID BUCKET MIB: Cloudflare_eio against the live API.
   - DNS records of ZONE, 2 per page, and a missing record (token from
     $CLOUDFLARE_API_TOKEN_FILE, default ~/.config/cloudflare/api-token);
   - certificates that must be rejected (badssl.com);
   - MIB MiB streamed through R2's REST API and back, with and without a
     length (token from $CLOUDFLARE_R2_TOKEN_FILE, default
     ~/.config/cloudflare/r2-token), and the peak memory. *)
module R = Cloudflare_runtime
module Dns = Cloudflare_api_dns.Records
module Objects = Cloudflare_api_r2.Objects
open Live_common

(* A source giving the chunks of [next ()] until [None]. *)
module Gen_source = struct
  type t = { next : unit -> string option; mutable pending : string }

  let read_methods = []

  let rec single_read t buf =
    if t.pending = "" then (
      match t.next () with
      | None -> raise End_of_file
      | Some s ->
          t.pending <- s;
          single_read t buf)
    else
      let k = min (Cstruct.length buf) (String.length t.pending) in
      Cstruct.blit_from_string t.pending 0 buf 0 k;
      t.pending <- String.sub t.pending k (String.length t.pending - k);
      k
end

let gen_source next =
  let ops = Eio.Flow.Pi.source (module Gen_source) in
  Eio.Resource.T ({ Gen_source.next; pending = "" }, ops)

let () =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let client =
    Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env)
      ~clock:(Eio.Stdenv.clock env) ()
  in
  let zone_name = Sys.argv.(1)
  and account_id = Sys.argv.(2)
  and bucket = Sys.argv.(3) in
  let mb = int_of_string Sys.argv.(4) in
  (* DNS *)
  let auth = R.Token (token "CLOUDFLARE_API_TOKEN_FILE" "api-token") in
  (match
     Cloudflare_eio.all
       (Cloudflare_eio.Client.make auth client)
       (Cloudflare_api_zones.list ~name:zone_name ())
   with
  | [] -> Printf.printf "no zone %s\n" zone_name
  | zone :: _ ->
      Printf.printf "zone %s\n" zone.name;
      let pages =
        Cloudflare_eio.fold_pages
          (Cloudflare_eio.Client.make auth client)
          (fun n (p : _ R.page) ->
            List.iter (fun r -> Printf.printf "  %s\n" (describe r)) p.items;
            n + 1)
          0
          (Dns.list ~zone_id:zone.id ~per_page:2. ())
      in
      Printf.printf "(%d pages of 2)\n" pages;
      Printf.printf "get missing record: %s\n"
        (try
           ignore
             (Cloudflare_eio.run
                (Cloudflare_eio.Client.make auth client)
                (Dns.get ~zone_id:zone.id
                   ~dns_record_id:"00000000000000000000000000000000" ()));
           "unexpected success"
         with R.Error e -> Format.asprintf "%a" R.pp_error e));
  (* TLS *)
  List.iter
    (fun host ->
      Printf.printf "TLS %-26s %s\n%!" host
        (tls_outcome (fun () ->
             Cloudflare_eio.run
               (Cloudflare_eio.Client.with_ ~retry:Cloudflare_eio.no_retry
                  (Cloudflare_eio.Client.make ~base_url:("https://" ^ host)
                     (R.Token "not-a-token") client))
               (Cloudflare_api_zones.list ()))))
    bad_hosts;
  (* R2 streaming *)
  let auth = R.Token (token "CLOUDFLARE_R2_TOKEN_FILE" "r2-token") in
  let n = mb * 1024 * 1024 in
  List.iter
    (fun with_length ->
      let key =
        Printf.sprintf "ocaml-cloudflare-test/stream-eio/%08x" (Random.bits ())
      in
      let gen = generator n in
      let source = gen_source gen in
      let t0 = Unix.gettimeofday () in
      let r2 =
        Cloudflare_r2_eio.v ~account_id ~bucket
          (Cloudflare_eio.Client.make auth client)
      in
      Cloudflare_r2_eio.put_stream
        ?length:(if with_length then Some n else None)
        r2 key source;
      let t1 = Unix.gettimeofday () in
      let bytes, chunks, sum =
        match
          Cloudflare_r2_eio.get_stream r2 key (fun _info body ->
              let buf = Cstruct.create 65536 in
              let rec loop acc =
                match Eio.Flow.single_read body buf with
                | k -> loop (add acc (Cstruct.to_string ~len:k buf))
                | exception End_of_file -> acc
              in
              loop start)
        with
        | Some r -> r
        | None -> failwith "object not found"
      in
      let t2 = Unix.gettimeofday () in
      Cloudflare_r2_eio.delete r2 key;
      Printf.printf "R2 %d MiB %s length: %s (up %.1fs, down %.1fs)\n%!" mb
        (if with_length then "with" else "without")
        (verdict ~n ~expected:(gen_sum n) (bytes, chunks, sum))
        (t1 -. t0) (t2 -. t1))
    [ true; false ];
  (* A 2 s idle timeout: the body is sent (it keeps moving), but R2 then
     takes longer than that to answer, so the upload times out. *)
  let key =
    Printf.sprintf "ocaml-cloudflare-test/stream-eio/%08x" (Random.bits ())
  in
  let t0 = Unix.gettimeofday () in
  let r =
    try
      ignore
        (Cloudflare_eio.upload ~length:n
           (Cloudflare_eio.Client.with_ ~timeout:2.
              (Cloudflare_eio.Client.make auth client))
           (gen_source (generator n))
           (Objects.put ~account_id ~bucket_name:bucket ~object_key:key ~body:""
              ()));
      "NOT TIMED OUT"
    with R.Error e -> Format.asprintf "%a" R.pp_error e
  in
  Printf.printf "R2 %d MiB upload, idle timeout 2s: %s (%.1fs)\n%!" mb r
    (Unix.gettimeofday () -. t0);
  ignore
    (try
       Some
         (Cloudflare_eio.run
            (Cloudflare_eio.Client.make auth client)
            (Objects.delete ~account_id ~bucket_name:bucket ~object_key:key ()))
     with R.Error _ -> None);
  Printf.printf "peak memory: %d MiB\n" (peak_kib () / 1024)
