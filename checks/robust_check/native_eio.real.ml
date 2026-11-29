(* native_eio BASE_URL: the checks of check.ml, with Cloudflare_eio. *)
module R = Cloudflare_runtime

let hits_jsont = Jsont.Object.map Fun.id |> Jsont.Object.mem "hits" Jsont.int ~enc:Fun.id |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* The services (KV, R2), through a client: its logger and base URL must
   apply to a plain call and to a stream. *)
let services_summary ~base_url events =
  let kind = function
    | R.Log.Request _ -> "request"
    | R.Log.Response { status; _ } -> "response " ^ string_of_int status
    | R.Log.Retry _ -> "retry"
    | R.Log.Failure _ -> "failure"
  in
  let url = function
    | R.Log.Request { url; _ } | R.Log.Response { url; _ } | R.Log.Retry { url; _ } | R.Log.Failure { url; _ } -> url
  in
  Printf.sprintf "services through a client: %s; all at base_url: %b"
    (String.concat ", " (List.map kind events))
    (events <> [] && List.for_all (fun e -> String.starts_with ~prefix:base_url (url e)) events)

(* A source giving [n] chunks of 1,000 bytes, one every [every] seconds. *)
module Slow_source = struct
  type t = { clock : float Eio.Time.clock_ty Eio.Resource.t; every : float; mutable left : int; mutable pending : int }

  let read_methods = []

  let single_read t buf =
    if t.pending = 0 then begin
      if t.left = 0 then raise End_of_file;
      Eio.Time.sleep t.clock t.every;
      t.left <- t.left - 1;
      t.pending <- 1000
    end;
    let k = min t.pending (Cstruct.length buf) in
    Cstruct.memset (Cstruct.sub buf 0 k) (Char.code 'u');
    t.pending <- t.pending - k;
    k
end

let slow_source =
  let ops = Eio.Flow.Pi.source (module Slow_source) in
  fun ~clock ~every ~n ->
    (Eio.Resource.T ({ Slow_source.clock; every; left = n; pending = 0 }, ops) :> Eio.Flow.source_ty Eio.Resource.t)

let () =
  Eio_main.run @@ fun env ->
  let client = Cloudflare_eio.make ~net:(Eio.Stdenv.net env) ~clock:(Eio.Stdenv.clock env) () in
  let base_url = Sys.argv.(1) in
  Random.self_init ();
  let id = Printf.sprintf "%08x" (Random.bits ()) in
  let auth = R.Token "unused" in
  let now () = Eio.Time.now (Eio.Stdenv.clock env) in
  (* With [~via_client:true], through a client made by [Client.from_env]. *)
  let getenv base_url = function
    | "CLOUDFLARE_API_TOKEN" -> Some "unused"
    | "CLOUDFLARE_BASE_URL" -> Some base_url
    | _ -> None
  in
  let case ?timeout ?retry ?user_agent ?(via_client = false) ?(base_url = base_url) name path =
    let op = R.make ~meth:`GET ~path:(path ^ "/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) () in
    let retries = ref [] in
    let on_retry ~attempt ~delay e = retries := Printf.sprintf "#%d after %.2fs (%s)" attempt delay (Format.asprintf "%a" R.pp_error e) :: !retries in
    let t0 = now () in
    let outcome =
      try Printf.sprintf "ok, server saw %d request(s)" ((if via_client then Cloudflare_eio.Client.run ~on_retry (Cloudflare_eio.Client.from_env ~getenv:(getenv base_url) ?timeout ?retry ?user_agent client) op else Cloudflare_eio.run ~base_url ?timeout ?retry ~on_retry ?user_agent ~auth client op))
      with R.Error e -> Format.asprintf "error: %a" R.pp_error e
    in
    Printf.printf "%-34s %-45s %.1fs\n%!" name outcome (now () -. t0);
    List.iter (fun r -> Printf.printf "    retry %s\n" r) (List.rev !retries)
  in
  case "503, 503, then 200" "/flaky";
  case "429 with Retry-After: 1" "/ratelimit";
  case "always 503 (2 retries)" "/always503";
  case "400 (not retried)" "/bad";
  case "slow (3s), timeout 1s, no retry" ~timeout:1. ~retry:Cloudflare_eio.no_retry "/slow";
  case "slow (3s), timeout 5s" ~timeout:5. "/slow";
  case "503, Retry-After as an HTTP date" "/retrydate";
  case "always 503, retrying only 429" ~retry:{ Cloudflare_eio.default_retry with retryable = ( = ) 429 } "/always503";
  case "User-Agent" ~user_agent:"robust-check/1" "/ua";
  case "Client.from_env, User-Agent" ~via_client:true ~user_agent:"robust-check/1" "/ua";
  case "closed port (transport error)" ~base_url:"http://127.0.0.1:1" ~retry:{ Cloudflare_eio.default_retry with initial_delay = 0.2 } "/x";
  let events = ref [] in
  let c = Cloudflare_eio.Client.make ~base_url ~log:(fun e -> events := e :: !events) (R.Token "unused") client in
  ignore (Cloudflare_services_eio.Kv.get (Cloudflare_services_eio.Kv.v ~account_id:"acc" ~namespace_id:id c) "key");
  ignore
    (Cloudflare_services_eio.R2.get_stream (Cloudflare_services_eio.R2.v ~account_id:"acc" ~bucket:id c) "key" (fun _ body ->
         Eio.Buf_read.(parse_exn take_all) body ~max_size:1_000_000));
  print_endline (services_summary ~base_url (List.rev !events));
  (* Streamed bodies (as in check.ml). *)
  let clock = Eio.Stdenv.clock env in
  let scase name f =
    let t0 = now () in
    let outcome = try f () with R.Error e -> Format.asprintf "error: %a" R.pp_error e in
    Printf.printf "%-34s %-45s %.1fs\n%!" name outcome (now () -. t0)
  in
  let raw path = R.make ~meth:`GET ~path:(path ^ "/" ^ id) ~response:R.Text () in
  let read_all (d : Cloudflare_eio.download) =
    Printf.sprintf "ok, %d bytes" (String.length (Eio.Buf_read.(parse_exn take_all) d.body ~max_size:max_int))
  in
  scase "stalled 2xx body, timeout 1s" (fun () ->
      Cloudflare_eio.download ~base_url ~timeout:1. ~auth client (raw "/stall") read_all);
  scase "stalled error body, timeout 1s" (fun () ->
      Cloudflare_eio.download ~base_url ~timeout:1. ~retry:Cloudflare_eio.no_retry ~auth client (raw "/stallerr") read_all);
  scase "download unread past its timeout" (fun () ->
      Cloudflare_eio.download ~base_url ~timeout:1. ~auth client (raw "/big") (fun d ->
          Eio.Time.sleep clock 2.5;
          read_all d));
  let upload_op = R.make ~meth:`PUT ~path:("/upload/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) () in
  scase "upload of 2.5s, progressing, timeout 1s" (fun () ->
      Printf.sprintf "ok, server saw %d bytes"
        (Cloudflare_eio.upload ~base_url ~timeout:1. ~auth client (slow_source ~clock ~every:0.5 ~n:5) upload_op));
  scase "upload stalling, timeout 1s" (fun () ->
      Printf.sprintf "ok, server saw %d bytes"
        (Cloudflare_eio.upload ~base_url ~timeout:1. ~auth client (slow_source ~clock ~every:3. ~n:2) upload_op));
  scase "upload answered early (401)" (fun () ->
      Printf.sprintf "ok, server saw %d bytes"
        (Cloudflare_eio.upload ~base_url ~timeout:5. ~auth client
           (Eio.Flow.string_source (String.make (320 * 65536) 'u'))
           (R.make ~meth:`PUT ~path:("/early/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) ())));
  scase "request body, accepted" (fun () ->
      Printf.sprintf "ok, server saw %d bytes" (Cloudflare_eio.run ~base_url ~timeout:5. ~auth client (R.make ~meth:`PUT ~path:("/upload/" ^ id) ~body:(R.Raw_body { content_type = "application/octet-stream"; data = String.make 1234 'b' }) ~response:(R.Json (R.result_jsont hits_jsont)) ())));
  scase "request body answered early (401)" (fun () ->
      Printf.sprintf "ok, server saw %d bytes" (Cloudflare_eio.run ~base_url ~timeout:5. ~auth client (R.make ~meth:`PUT ~path:("/early/" ^ id) ~body:(R.Raw_body { content_type = "application/octet-stream"; data = String.make (320 * 65536) 'u' }) ~response:(R.Json (R.result_jsont hits_jsont)) ())));
  scase "6 unread downloads, then a request" (fun () ->
      Eio.Switch.run @@ fun sw ->
      for _ = 1 to 6 do
        Eio.Fiber.fork ~sw (fun () ->
            try Cloudflare_eio.download ~base_url ~timeout:5. ~auth client (raw "/big") (fun _ -> Eio.Time.sleep clock 1.5)
            with R.Error _ -> ())
      done;
      Eio.Time.sleep clock 0.5;
      Printf.sprintf "ok, server saw %d request(s)"
        (Cloudflare_eio.run ~base_url ~timeout:5. ~retry:Cloudflare_eio.no_retry ~auth client
           (R.make ~meth:`GET ~path:("/x/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) ())))
