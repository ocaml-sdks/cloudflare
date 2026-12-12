(* Cloudflare_lwt against a local fault-injection server (base_url):
   Cloudflare's envelope (a retried request, an error), Client.from_env
   (the CLOUDFLARE_ variables) with Cloudflare's User-Agent, and the
   services through a client. The runners' retries, timeouts and streamed
   bodies are checked in openapi-gen (checks/robust). [now] gives the time
   in seconds; [sleep] is unused. *)

let ( let* ) = Lwt.bind

module R = Cloudflare_runtime

let hits_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "hits" Jsont.int ~enc:Fun.id
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

(* The services (KV, R2), through a client: its logger and base URL must
   apply to a plain call and to a stream. *)
let services_summary ~base_url events =
  let kind = function
    | R.Log.Request _ -> "request"
    | R.Log.Response { status; _ } -> "response " ^ string_of_int status
    | R.Log.Retry _ -> "retry"
    | R.Log.Failure _ -> "failure"
    | R.Log.Redirect _ -> "redirect"
  in
  let url = function
    | R.Log.Request { url; _ }
    | R.Log.Response { url; _ }
    | R.Log.Retry { url; _ }
    | R.Log.Failure { url; _ }
    | R.Log.Redirect { url; _ } ->
        url
  in
  Printf.sprintf "services through a client: %s; all at base_url: %b"
    (String.concat ", " (List.map kind events))
    (events <> []
    && List.for_all
         (fun e -> String.starts_with ~prefix:base_url (url e))
         events)

let run ~now ~sleep:_ ~base_url =
  Random.self_init ();
  let id = Printf.sprintf "%08x" (Random.bits ()) in
  let buf = Buffer.create 512 in
  let line fmt =
    Printf.ksprintf (fun s -> Buffer.add_string buf (s ^ "\n")) fmt
  in
  let auth = R.Token "unused" in
  (* With [~via_client:true], through a client made by [Client.from_env]. *)
  let getenv base_url = function
    | "CLOUDFLARE_API_TOKEN" -> Some "unused"
    | "CLOUDFLARE_BASE_URL" -> Some base_url
    | _ -> None
  in
  let case ?timeout ?retry ?user_agent ?(via_client = false)
      ?(base_url = base_url) name path =
    let op =
      R.make ~meth:`GET
        ~path:(path ^ "/" ^ id)
        ~response:(R.Json (R.result_jsont hits_jsont))
        ()
    in
    let retries = ref [] in
    let on_retry ~attempt ~delay e =
      retries :=
        Printf.sprintf "#%d after %.2fs (%s)" attempt delay
          (Format.asprintf "%a" R.pp_error e)
        :: !retries
    in
    let t0 = now () in
    let* outcome =
      Lwt.catch
        (fun () ->
          Lwt.map
            (fun h -> Printf.sprintf "ok, server saw %d request(s)" h)
            (if via_client then
               Cloudflare_lwt.run
                 (Cloudflare_lwt.Client.with_ ~on_retry
                    (Cloudflare_lwt.Client.from_env ~getenv:(getenv base_url)
                       ?timeout ?retry ?user_agent ()))
                 op
             else
               Cloudflare_lwt.run
                 (Cloudflare_lwt.Client.with_ ?timeout ?retry ~on_retry
                    (Cloudflare_lwt.Client.make ~base_url ?user_agent auth))
                 op))
        (function
          | Cloudflare_lwt.Error e ->
              Lwt.return (Format.asprintf "error: %a" R.pp_error e)
          | e -> Lwt.fail e)
    in
    line "%-34s %-45s %.1fs" name outcome (now () -. t0);
    List.iter (fun r -> line "    retry %s" r) (List.rev !retries);
    Lwt.return ()
  in
  let* () = case "503, 503, then 200" "/flaky" in
  let* () = case "400 (not retried)" "/bad" in
  let* () =
    case "Client.from_env, User-Agent" ~via_client:true
      ~user_agent:"robust-check/1" "/ua"
  in
  let* () =
    let events = ref [] in
    let client =
      Cloudflare_lwt.Client.make ~base_url
        ~log:(fun e -> events := e :: !events)
        (R.Token "unused")
    in
    let* _ =
      Cloudflare_kv_lwt.get
        (Cloudflare_kv_lwt.v ~account_id:"acc" ~namespace_id:id client)
        "key"
    in
    let* s =
      Cloudflare_r2_lwt.get_stream
        (Cloudflare_r2_lwt.v ~account_id:"acc" ~bucket:id client)
        "key"
    in
    let* () =
      match s with
      | Some (_, d) -> Lwt_stream.junk_while (fun _ -> true) d.body
      | None -> Lwt.return ()
    in
    line "%s" (services_summary ~base_url (List.rev !events));
    Lwt.return ()
  in
  Lwt.return (Buffer.contents buf)
