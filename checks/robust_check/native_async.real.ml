(* native_async BASE_URL: the checks of check.ml, with Cloudflare_async. *)
module R = Cloudflare_runtime
open Async_kernel

let ( let* ) d f = Deferred.bind d ~f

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

let main () =
  let base_url = Sys.argv.(1) in
  Random.self_init ();
  let id = Printf.sprintf "%08x" (Random.bits ()) in
  let auth = R.Token "unused" in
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
    let t0 = Unix.gettimeofday () in
    let* r = Monitor.try_with ~extract_exn:true (fun () -> (if via_client then Cloudflare_async.Client.run ~on_retry (Cloudflare_async.Client.from_env ~getenv:(getenv base_url) ?timeout ?retry ?user_agent ()) op else Cloudflare_async.run ~base_url ?timeout ?retry ~on_retry ?user_agent ~auth op)) in
    let outcome =
      match r with
      | Ok h -> Printf.sprintf "ok, server saw %d request(s)" h
      | Error (R.Error e) -> Format.asprintf "error: %a" R.pp_error e
      | Error e -> raise e
    in
    Printf.printf "%-34s %-45s %.1fs\n%!" name outcome (Unix.gettimeofday () -. t0);
    List.iter (fun r -> Printf.printf "    retry %s\n" r) (List.rev !retries);
    Deferred.unit
  in
  let* () = case "503, 503, then 200" "/flaky" in
  let* () = case "429 with Retry-After: 1" "/ratelimit" in
  let* () = case "always 503 (2 retries)" "/always503" in
  let* () = case "400 (not retried)" "/bad" in
  let* () = case "slow (3s), timeout 1s, no retry" ~timeout:1. ~retry:Cloudflare_async.no_retry "/slow" in
  let* () = case "slow (3s), timeout 5s" ~timeout:5. "/slow" in
  let* () = case "503, Retry-After as an HTTP date" "/retrydate" in
  let* () = case "always 503, retrying only 429" ~retry:{ Cloudflare_async.default_retry with retryable = ( = ) 429 } "/always503" in
  let* () = case "User-Agent" ~user_agent:"robust-check/1" "/ua" in
  let* () = case "Client.from_env, User-Agent" ~via_client:true ~user_agent:"robust-check/1" "/ua" in
  let* () = case "closed port (transport error)" ~base_url:"http://127.0.0.1:1" ~retry:{ Cloudflare_async.default_retry with initial_delay = 0.2 } "/x" in
  let events = ref [] in
  let c = Cloudflare_async.Client.make ~base_url ~log:(fun e -> events := e :: !events) (R.Token "unused") in
  let* _ = Cloudflare_services_async.Kv.get (Cloudflare_services_async.Kv.v ~account_id:"acc" ~namespace_id:id c) "key" in
  let* s = Cloudflare_services_async.R2.get_stream (Cloudflare_services_async.R2.v ~account_id:"acc" ~bucket:id c) "key" in
  let* () = match s with Some (_, d) -> Pipe.drain d.body | None -> Deferred.unit in
  print_endline (services_summary ~base_url (List.rev !events));
  (* Streamed bodies (as in check.ml). A body is whole only if [transfer]
     says so. *)
  let sleep s = Clock_ns.after (Core.Time_ns.Span.of_sec s) in
  let scase name f =
    let t0 = Unix.gettimeofday () in
    let* r = Monitor.try_with ~extract_exn:true f in
    let outcome =
      match r with Ok s -> s | Error (R.Error e) -> Format.asprintf "error: %a" R.pp_error e | Error e -> raise e
    in
    Printf.printf "%-34s %-45s %.1fs\n%!" name outcome (Unix.gettimeofday () -. t0);
    Deferred.unit
  in
  let raw path = R.make ~meth:`GET ~path:(path ^ "/" ^ id) ~response:R.Text () in
  let read_all (d : Cloudflare_async.download) =
    let* l = Pipe.to_list d.body in
    let* t = d.transfer in
    match t with Ok () -> return (Printf.sprintf "ok, %d bytes" (String.length (String.concat "" l))) | Error e -> raise (R.Error e)
  in
  let* () =
    scase "stalled 2xx body, timeout 1s" (fun () ->
        let* d = Cloudflare_async.download ~base_url ~timeout:1. ~auth (raw "/stall") in
        read_all d)
  in
  let* () =
    scase "stalled error body, timeout 1s" (fun () ->
        let* d = Cloudflare_async.download ~base_url ~timeout:1. ~retry:Cloudflare_async.no_retry ~auth (raw "/stallerr") in
        read_all d)
  in
  let* () =
    scase "download unread past its timeout" (fun () ->
        let* d = Cloudflare_async.download ~base_url ~timeout:1. ~auth (raw "/big") in
        let* () = sleep 2.5 in
        read_all d)
  in
  let upload_op = R.make ~meth:`PUT ~path:("/upload/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) () in
  let chunks ~every ~n =
    Pipe.create_reader ~close_on_exception:true (fun w ->
        let rec loop i =
          if i > n then Deferred.unit
          else
            let* () = sleep every in
            let* () = Pipe.write w (String.make 1000 'u') in
            loop (i + 1)
        in
        loop 1)
  in
  let* () =
    scase "upload of 2.5s, progressing, timeout 1s" (fun () ->
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d bytes")
          (Cloudflare_async.upload ~base_url ~timeout:1. ~auth (chunks ~every:0.5 ~n:5) upload_op))
  in
  let* () =
    scase "upload stalling, timeout 1s" (fun () ->
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d bytes")
          (Cloudflare_async.upload ~base_url ~timeout:1. ~auth (chunks ~every:3. ~n:2) upload_op))
  in
  let* () =
    scase "upload answered early (401)" (fun () ->
        let big = Pipe.of_list (List.init 320 (fun _ -> String.make 65536 'u')) in
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d bytes")
          (Cloudflare_async.upload ~base_url ~timeout:5. ~auth big
             (R.make ~meth:`PUT ~path:("/early/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) ())))
  in
  let* () =
    scase "request body, accepted" (fun () ->
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d bytes") (Cloudflare_async.run ~base_url ~timeout:5. ~auth (R.make ~meth:`PUT ~path:("/upload/" ^ id) ~body:(R.Raw_body { content_type = "application/octet-stream"; data = String.make 1234 'b' }) ~response:(R.Json (R.result_jsont hits_jsont)) ())))
  in
  let* () =
    scase "request body answered early (401)" (fun () ->
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d bytes") (Cloudflare_async.run ~base_url ~timeout:5. ~auth (R.make ~meth:`PUT ~path:("/early/" ^ id) ~body:(R.Raw_body { content_type = "application/octet-stream"; data = String.make (320 * 65536) 'u' }) ~response:(R.Json (R.result_jsont hits_jsont)) ())))
  in
  let* () =
    scase "6 unread downloads, then a request" (fun () ->
        let* _ds =
          Deferred.List.map ~how:`Parallel [ 1; 2; 3; 4; 5; 6 ] ~f:(fun _ ->
              Cloudflare_async.download ~base_url ~timeout:5. ~auth (raw "/big"))
        in
        let* () = sleep 0.5 in
        Deferred.map ~f:(Printf.sprintf "ok, server saw %d request(s)")
          (Cloudflare_async.run ~base_url ~timeout:5. ~retry:Cloudflare_async.no_retry ~auth
             (R.make ~meth:`GET ~path:("/x/" ^ id) ~response:(R.Json (R.result_jsont hits_jsont)) ())))
  in
  Deferred.unit

let () = Async_unix.Thread_safe.block_on_async_exn main
