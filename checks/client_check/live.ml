(* live [PER_PAGE]: read-only checks of Cloudflare_lwt.Client against the
   live API. Credentials from the environment (CLOUDFLARE_API_TOKEN, ...);
   KV calls use CLOUDFLARE_KV_TOKEN if set. CLOUDFLARE_LOG=debug shows
   the requests. Creates and changes nothing. *)

module R = Cloudflare_runtime
module C = Cloudflare_lwt

let ( let* ) = Lwt.bind
let events = ref 0
let env_log = R.Log.from_env ()

let log e =
  incr events;
  Option.iter (fun f -> f e) env_log

let () =
  let per_page =
    if Array.length Sys.argv > 1 then float_of_string Sys.argv.(1) else 5.
  in
  Lwt_main.run
  @@
  let client =
    C.Client.from_env ~log ~user_agent:"ocaml-cloudflare-client-check/1" ()
  in
  let* accounts = C.all client (Cloudflare_api_accounts.list ()) in
  Printf.printf "accounts: %d\n" (List.length accounts);
  let* zones = C.all client (Cloudflare_api_zones.list ()) in
  Printf.printf "zones: %d\n" (List.length zones);
  let* pages, items =
    C.fold_pages client
      (fun (pages, items) (p : _ R.page) ->
        Lwt.return (pages + 1, items + List.length p.items))
      (0, 0)
      (Cloudflare_api_zones.list ~per_page ())
  in
  Printf.printf "zones, %.0f per page: %d items in %d pages\n" per_page items
    pages;
  let* () =
    match zones with
    | [] -> Lwt.return ()
    | (zone : Cloudflare_api_zones.Zone.t) :: _ ->
        let* pages, items =
          C.fold_pages client
            (fun (pages, items) (p : _ R.page) ->
              Lwt.return (pages + 1, items + List.length p.items))
            (0, 0)
            (Cloudflare_api_dns.Records.list ~zone_id:zone.id ~per_page ())
        in
        Printf.printf
          "DNS records of the zone, %.0f per page: %d items in %d pages\n"
          per_page items pages;
        Lwt.return ()
  in
  let* () =
    match accounts with
    | [] -> Lwt.return ()
    | (account : Cloudflare_api_accounts.Account.t) :: _ ->
        let getenv = function
          | "CLOUDFLARE_API_TOKEN" -> (
              match Sys.getenv_opt "CLOUDFLARE_KV_TOKEN" with
              | Some t -> Some t
              | None -> Sys.getenv_opt "CLOUDFLARE_API_TOKEN")
          | v -> Sys.getenv_opt v
        in
        let kv_client =
          C.Client.from_env ~getenv ~log
            ~user_agent:"ocaml-cloudflare-client-check/1" ()
        in
        Lwt.catch
          (fun () ->
            let* namespaces =
              C.all kv_client
                (Cloudflare_api_kv.Namespaces.list ~account_id:account.id ())
            in
            Printf.printf "KV namespaces: %d\n" (List.length namespaces);
            match namespaces with
            | [] -> Lwt.return ()
            | (ns : Cloudflare_api_kv.Namespaces.Namespace.t) :: _ -> (
                let kv =
                  Cloudflare_kv_lwt.v ~account_id:account.id ~namespace_id:ns.id
                    kv_client
                in
                (* A list paged by cursor, followed to its last page. *)
                let* pages, items =
                  C.fold_pages kv_client
                    (fun (pages, items) (p : _ R.page) ->
                      Lwt.return (pages + 1, items + List.length p.items))
                    (0, 0)
                    (Cloudflare_api_kv.Keys.list ~account_id:account.id
                       ~namespace_id:ns.id ~limit:10. ())
                in
                Printf.printf
                  "keys in the first namespace, 10 per page: %d items in %d \
                   pages\n"
                  items pages;
                let* page = Cloudflare_kv_lwt.list ~limit:10 kv in
                Printf.printf
                  "keys in the first namespace (first page of 10): %d, more: %b\n"
                  (List.length page.keys) (page.cursor <> None);
                match page.keys with
                | [] -> Lwt.return ()
                | k :: _ ->
                    let* v = Cloudflare_kv_lwt.get kv k.name in
                    Printf.printf "first key's value: %s\n"
                      (match v with
                      | Some v -> Printf.sprintf "%d bytes" (String.length v)
                      | None -> "none");
                    Lwt.return ()))
          (function
            | R.Error e -> Lwt.return (Format.printf "KV: %a@." R.pp_error e)
            | e -> Lwt.fail e)
  in
  Printf.printf "log events: %d\n" !events;
  (* TLS: certificates that must be rejected (no Cloudflare call). *)
  Lwt_list.iter_s
    (fun host ->
      let* r =
        Lwt.catch
          (fun () ->
            Lwt.map Result.ok
              (Cloudflare_lwt.run
                 (Cloudflare_lwt.Client.with_ ~retry:Cloudflare_lwt.no_retry
                    (Cloudflare_lwt.Client.make ~base_url:("https://" ^ host)
                       (R.Token "not-a-token")))
                 (Cloudflare_api_zones.list ())))
          (function
            | Cloudflare_lwt.Error e -> Lwt.return (Error e) | e -> Lwt.fail e)
      in
      Lwt.return
        (Printf.printf "TLS %-26s %s\n" host
           (match r with
           | Error (R.Transport msg) -> "rejected: " ^ msg
           | Error e -> Format.asprintf "NOT REJECTED (got %a)" R.pp_error e
           | Ok _ -> "NOT REJECTED")))
    [ "expired.badssl.com"; "wrong.host.badssl.com"; "self-signed.badssl.com" ]
