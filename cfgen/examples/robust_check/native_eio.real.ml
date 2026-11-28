(* native_eio BASE_URL: the checks of check.ml, with Cloudflare_eio. *)
module R = Cloudflare_runtime

let hits_jsont = Jsont.Object.map Fun.id |> Jsont.Object.mem "hits" Jsont.int ~enc:Fun.id |> Jsont.Object.skip_unknown |> Jsont.Object.finish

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
  case "closed port (transport error)" ~base_url:"http://127.0.0.1:1" ~retry:{ Cloudflare_eio.default_retry with initial_delay = 0.2 } "/x"
