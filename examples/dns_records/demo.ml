(* Shared by the native program and the Worker: the same code, linked with
   openapi-lwt-curl, openapi-lwt-cohttp or openapi-lwt-js. *)

module R = Cloudflare_runtime
module Dns = Cloudflare_api_dns.Records
module Zones = Cloudflare_api_zones

let ( let* ) = Lwt.bind

let describe (r : Dns.Dns_record_response.t) =
  let kind, content =
    match r.type_ with
    | A x -> ("A", x.content)
    | AAAA x -> ("AAAA", x.content)
    | CNAME x -> ("CNAME", x.content)
    | MX x -> ("MX", x.content)
    | TXT x -> ("TXT", x.content)
    | _ -> ("other", None)
  in
  Printf.sprintf "%-6s %-24s %-24s %s" kind r.name
    (Option.value ~default:"" content)
    (* A date-time, a Ptime.t *)
    (match r.modified_on with
    | Some t -> "modified " ^ R.date_time_to_string t
    | None -> "")

(* Look a zone up by name, then list its records, [per_page] at a time.
   Errors are Lwt failures (exception Cloudflare_lwt.Error). *)
let report ~client ~zone_name ~per_page =
  let b = Buffer.create 256 in
  let line fmt =
    Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt
  in
  Lwt.catch
    (fun () ->
      let* zones =
        Cloudflare_lwt.Client.all client (Zones.list ~name:zone_name ())
      in
      match zones with
      | [] -> Lwt.return (line "no zone %s" zone_name)
      | zone :: _ ->
          line "zone %s (%s)" zone.name zone.id;
          let* pages =
            Cloudflare_lwt.Client.fold_pages client
              (fun n (p : _ R.page) ->
                List.iter (fun r -> line "  %s" (describe r)) p.items;
                Lwt.return (n + 1))
              0
              (Dns.list ~zone_id:zone.id ~per_page ())
          in
          line "(%d pages of %.0f)" pages per_page;
          Lwt.catch
            (fun () ->
              let* _ =
                Cloudflare_lwt.Client.run client
                  (Dns.get ~zone_id:zone.id
                     ~dns_record_id:"00000000000000000000000000000000" ())
              in
              Lwt.return (line "get missing record: unexpected success"))
            (function
              | Cloudflare_lwt.Error e ->
                  Lwt.return
                    (line "get missing record: %s"
                       (Format.asprintf "%a" R.pp_error e))
              | e -> Lwt.fail e))
    (function
      | Cloudflare_lwt.Error e ->
          Lwt.return (line "error: %s" (Format.asprintf "%a" R.pp_error e))
      | e -> Lwt.fail e)
  |> Lwt.map (fun () -> Buffer.contents b)
