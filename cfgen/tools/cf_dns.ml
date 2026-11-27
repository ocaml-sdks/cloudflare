(* cf_dns ZONE_NAME [PER_PAGE]: list the DNS records of a zone, through the
   generated bindings and the curl transport. Read-only. The API token is
   read from $CLOUDFLARE_API_TOKEN_FILE (default ~/.config/cloudflare/api-token). *)

module R = Cloudflare_runtime
module Dns = Cloudflare_dns_records.Dns_records
module Zones = Cloudflare_zones.Zones

let token () =
  let file =
    match Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE" with
    | Some f -> f
    | None -> Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token"
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let or_fail = function Ok v -> v | Error e -> Format.eprintf "%a@." R.pp_error e; exit 1

let () =
  let name = Sys.argv.(1) in
  let per_page = if Array.length Sys.argv > 2 then float_of_string Sys.argv.(2) else 100. in
  let auth = R.Token (token ()) in
  let zones = or_fail (Cloudflare_curl.all ~auth (Zones.list ~name ())) in
  let zone = match zones with z :: _ -> z | [] -> prerr_endline "no such zone"; exit 1 in
  Printf.printf "zone %s (%s)\n" zone.name zone.id;
  (* Offset pagination, then cursor pagination (cursor = "" starts it). *)
  List.iter
    (fun (mode, op) ->
      let pages = ref 0 in
      let records =
        or_fail
          (Cloudflare_curl.fold_pages ~auth
             (fun acc (p : _ R.page) -> incr pages; acc @ p.items)
             [] op)
      in
      Printf.printf "%s pagination: %d records in %d pages\n" mode (List.length records) !pages;
      if mode = "offset" then
        List.iter
          (fun (r : Dns.Dns_record_response.t) ->
            let kind, content =
              match r.type_ with
              | A x -> ("A", x.content)
              | AAAA x -> ("AAAA", x.content)
              | CNAME x -> ("CNAME", x.content)
              | MX x -> ("MX", x.content)
              | TXT x -> ("TXT", x.content)
              | Other _ -> ("?", None)
              | _ -> ("other", None)
            in
            Printf.printf "  %-6s %-28s %-30s ttl=%s%s\n" kind r.name (Option.value ~default:"" content)
              (R.Query.float r.ttl) (if r.proxied then " proxied" else ""))
          records)
    [ ("offset", Dns.list ~zone_id:zone.id ~per_page ());
      ("cursor", Dns.list ~zone_id:zone.id ~per_page ~cursor:"" ()) ];
  (* An error response: a record that does not exist. *)
  match Cloudflare_curl.run ~auth (Dns.get ~zone_id:zone.id ~dns_record_id:"00000000000000000000000000000000" ()) with
  | Ok _ -> print_endline "unexpected success"
  | Error e -> Format.printf "get missing record: %a@." R.pp_error e
