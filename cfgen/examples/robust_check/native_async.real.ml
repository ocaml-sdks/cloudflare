(* native_async BASE_URL: the checks of check.ml, with Cloudflare_async. *)
module R = Cloudflare_runtime
open Async_kernel

let ( let* ) d f = Deferred.bind d ~f

let hits_jsont = Jsont.Object.map Fun.id |> Jsont.Object.mem "hits" Jsont.int ~enc:Fun.id |> Jsont.Object.skip_unknown |> Jsont.Object.finish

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
  case "closed port (transport error)" ~base_url:"http://127.0.0.1:1" ~retry:{ Cloudflare_async.default_retry with initial_delay = 0.2 } "/x"

let () = Async_unix.Thread_safe.block_on_async_exn main
