(* zone_report: the DNS records of each zone of the account, counted by
   type, with Eio. The zones are read concurrently, each in its own fiber,
   over one client. Read-only.

   Credentials from the environment: CLOUDFLARE_API_TOKEN (Zone: Read and
   DNS: Read), or the other variables of Cloudflare_eio.Client.from_env.
   CLOUDFLARE_LOG=debug shows the requests. *)

module C = Cloudflare_eio
module Records = Cloudflare_api_dns.Records

(* A record's type, as in the API ("A", "CNAME", ...): the "type" member
   of its JSON form. *)
let record_type (r : Records.Dns_record_response.t) =
  match Jsont.Json.encode Records.Dns_record_response.jsont r with
  | Ok (Jsont.Object (members, _)) -> (
      match List.find_opt (fun ((name, _), _) -> name = "type") members with
      | Some (_, Jsont.String (t, _)) -> t
      | _ -> "?")
  | _ -> "?"

let count_by_type records =
  let counts = Hashtbl.create 16 in
  List.iter
    (fun r ->
      let t = record_type r in
      Hashtbl.replace counts t
        (1 + Option.value ~default:0 (Hashtbl.find_opt counts t)))
    records;
  List.sort compare (List.of_seq (Hashtbl.to_seq counts))

let () =
  try
    Eio_main.run @@ fun env ->
    Eio.Switch.run @@ fun sw ->
    let conn =
      Cloudflare_eio.make ~sw ~net:(Eio.Stdenv.net env)
        ~clock:(Eio.Stdenv.clock env) ()
    in
    let client = C.Client.from_env ~user_agent:"zone-report/1.0" conn in
    let zones = C.all client (Cloudflare_api_zones.list ()) in
    let reports =
      Eio.Fiber.List.map ~max_fibers:8
        (fun (zone : Cloudflare_api_zones.Zone.t) ->
          let records = C.all client (Records.list ~zone_id:zone.id ()) in
          (zone.name, List.length records, count_by_type records))
        zones
    in
    List.iter
      (fun (name, n, counts) ->
        Printf.printf "%s: %d record%s (%s)\n" name n
          (if n = 1 then "" else "s")
          (String.concat ", "
             (List.map (fun (t, c) -> Printf.sprintf "%s %d" t c) counts)))
      reports
  with Cloudflare_runtime.Error e ->
    Format.eprintf "zone_report: %a@." Cloudflare_runtime.pp_error e;
    exit 1
