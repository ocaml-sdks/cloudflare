(* Retries, Retry-After and timeouts of Cloudflare_lwt, against a local
   fault-injection server (base_url). [now] gives the time in seconds. *)

let ( let* ) = Lwt.bind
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

let run ~now ~base_url =
  Random.self_init ();
  let id = Printf.sprintf "%08x" (Random.bits ()) in
  let buf = Buffer.create 512 in
  let line fmt = Printf.ksprintf (fun s -> Buffer.add_string buf (s ^ "\n")) fmt in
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
    let t0 = now () in
    let* outcome =
      Lwt.catch
        (fun () -> Lwt.map (fun h -> Printf.sprintf "ok, server saw %d request(s)" h) ((if via_client then Cloudflare_lwt.Client.run ~on_retry (Cloudflare_lwt.Client.from_env ~getenv:(getenv base_url) ?timeout ?retry ?user_agent ()) op else Cloudflare_lwt.run ~base_url ?timeout ?retry ~on_retry ?user_agent ~auth op)))
        (function Cloudflare_lwt.Error e -> Lwt.return (Format.asprintf "error: %a" R.pp_error e) | e -> Lwt.fail e)
    in
    line "%-34s %-45s %.1fs" name outcome (now () -. t0);
    List.iter (fun r -> line "    retry %s" r) (List.rev !retries);
    Lwt.return ()
  in
  let* () = case "503, 503, then 200" "/flaky" in
  let* () = case "429 with Retry-After: 1" "/ratelimit" in
  let* () = case "always 503 (2 retries)" "/always503" in
  let* () = case "400 (not retried)" "/bad" in
  let* () = case "slow (3s), timeout 1s, no retry" ~timeout:1. ~retry:Cloudflare_lwt.no_retry "/slow" in
  let* () = case "slow (3s), timeout 5s" ~timeout:5. "/slow" in
  let* () = case "503, Retry-After as an HTTP date" "/retrydate" in
  let* () = case "always 503, retrying only 429" ~retry:{ Cloudflare_lwt.default_retry with retryable = ( = ) 429 } "/always503" in
  let* () = case "User-Agent" ~user_agent:"robust-check/1" "/ua" in
  let* () = case "Client.from_env, User-Agent" ~via_client:true ~user_agent:"robust-check/1" "/ua" in
  let* () = case "closed port (transport error)" ~base_url:"http://127.0.0.1:1" ~retry:{ Cloudflare_lwt.default_retry with initial_delay = 0.2 } "/x" in
  let* () =
    let events = ref [] in
    let client = Cloudflare_lwt.Client.make ~base_url ~log:(fun e -> events := e :: !events) (R.Token "unused") in
    let* _ = Cloudflare_services_lwt.Kv.get (Cloudflare_services_lwt.Kv.v ~account_id:"acc" ~namespace_id:id client) "key" in
    let* s = Cloudflare_services_lwt.R2.get_stream (Cloudflare_services_lwt.R2.v ~account_id:"acc" ~bucket:id client) "key" in
    let* () = match s with Some (_, body) -> Lwt_stream.junk_while (fun _ -> true) body | None -> Lwt.return () in
    line "%s" (services_summary ~base_url (List.rev !events));
    Lwt.return ()
  in
  Lwt.return (Buffer.contents buf)
