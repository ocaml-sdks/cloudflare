open Cloudflare_api_dns.Records

let decode : type a. a Cloudflare_runtime.op -> string -> (a, string) result =
 fun op s ->
  match op.response with
  | Cloudflare_runtime.Json t -> Jsont_bytesrw.decode_string t s
  | Cloudflare_runtime.Text -> Ok s
  | Cloudflare_runtime.Empty -> Ok ()
  | Cloudflare_runtime.Exists -> Ok true
  | Cloudflare_runtime.Raw ->
      Ok { Cloudflare_runtime.status = 200; headers = []; body = s }
  | Cloudflare_runtime.Link_page _ -> Error "a Link page needs the headers"

let describe (r : Dns_record_response.t) =
  let detail =
    match r.type_ with
    | A a -> "A " ^ Option.value ~default:"?" a.content
    | MX m ->
        Printf.sprintf "MX %s (priority %s)"
          (Option.value ~default:"?" m.content)
          (Option.fold ~none:"-" ~some:Cloudflare_runtime.Query.float m.priority)
    | CAA c -> (
        match c.data with
        | Some d ->
            Printf.sprintf "CAA flags=%s tag=%s value=%s"
              (Option.fold ~none:"-" ~some:Cloudflare_runtime.Query.float
                 d.flags)
              (Option.value ~default:"-" d.tag)
              (Option.value ~default:"-" d.value)
        | None -> "CAA (no data)")
    | NS _ -> "NS"
    | Other j ->
        "unknown type, other members: "
        ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)
    | _ -> "other known type"
  in
  Printf.sprintf "%-17s ttl=%-6s %s" r.name
    (Cloudflare_runtime.Query.float r.ttl)
    detail

let read f = In_channel.with_open_bin f In_channel.input_all
let op = list ~zone_id:"023e105f4ecef8ad9ca31a8372d0c353" ()

let () =
  print_endline "== decode list response";
  (match decode op (read "list_response.json") with
  | Ok resp ->
      List.iter (fun r -> print_endline ("  " ^ describe r)) resp.items;
      Option.iter
        (fun (i : Cloudflare_runtime.page_info) ->
          Printf.printf "  result_info: page %s, total_count %s\n"
            (Option.fold ~none:"-" ~some:string_of_int i.page)
            (Option.fold ~none:"-" ~some:string_of_int i.total_count))
        resp.info
  | Error e -> print_endline ("  ERROR: " ^ e));
  print_endline
    "== decode with \"comment\": null (made nullable by overrides.json)";
  (match decode op (read "list_response_null_comment.json") with
  | Ok _ -> print_endline "  ok"
  | Error e ->
      print_endline
        ("  ERROR: " ^ String.concat " " (String.split_on_char '\n' e)));
  print_endline "== build a request";
  let op =
    list ~zone_id:"z/1" ~type_:Type.MX ~match_:Match.All ~tag:"env:prod"
      ~order:Order.Name ~direction:Direction.Desc ~page:2. ~per_page:50. ()
  in
  Printf.printf "  path: %s\n  query: %s\n" op.path
    (String.concat "&" (List.map (fun (k, v) -> k ^ "=" ^ v) op.query));
  print_endline "== encode a request body (create)";
  let body : Dns_record_post.t =
    {
      comment = Some (Some "Mail");
      name = Some "example.com";
      proxied = None;
      tags = None;
      ttl = Some 3600.;
      type_ =
        MX
          {
            settings = None;
            content = Some "mx.example.com";
            priority = Some 10.;
          };
    }
  in
  let op = create ~zone_id:"z" ~body () in
  (match op.body with
  | Some (Cloudflare_runtime.Json_body (t, v)) ->
      print_endline ("  " ^ Result.get_ok (Jsont_bytesrw.encode_string t v))
  | Some Cloudflare_runtime.(Raw_body _ | Multipart_body _ | Form_body _) ->
      print_endline "  not JSON?"
  | None -> ());
  print_endline "== export returns text";
  match (export ~zone_id:"z" ()).response with
  | Cloudflare_runtime.Text -> print_endline "  Text"
  | Cloudflare_runtime.Json _ -> print_endline "  Json?"

let () =
  print_endline "== encode an unknown-type record (Other)";
  let r : Dns_record_post.t =
    {
      comment = None;
      name = Some "x.example.com";
      proxied = None;
      tags = None;
      ttl = None;
      type_ =
        Other
          (Jsont.Json.object'
             [
               Jsont.Json.mem
                 (Jsont.Json.name "content")
                 (Jsont.Json.string "z");
             ]);
    }
  in
  print_endline
    ("  " ^ Result.get_ok (Jsont_bytesrw.encode_string Dns_record_post.jsont r))

let () =
  print_endline
    "== lenient decoding: required string null, required bool absent, empty \
     date-time";
  let s =
    {|{"success":true,"errors":[],"messages":[],"result":{"id":"i","name":null,"type":"A",
       "content":"192.0.2.1","proxiable":false,"ttl":1,"settings":{},"meta":{},"comment":null,
       "tags":[],"created_on":"2014-01-01T05:20:00.12345Z","modified_on":""}}|}
  in
  match decode (get ~zone_id:"z" ~dns_record_id:"i" ()) s with
  | Ok r ->
      Printf.printf
        "  name=%S proxied=%b comment=%s created_on=%s modified_on=%s\n" r.name
        r.proxied
        (match r.comment with None -> "None" | Some c -> c)
        (match r.created_on with
        | Some t -> Cloudflare_runtime.date_time_to_string t
        | None -> "None")
        (match r.modified_on with
        | Some t -> Cloudflare_runtime.date_time_to_string t
        | None -> "None")
  | Error e -> print_endline ("  ERROR: " ^ e)

let () =
  print_endline "== unknown record type: decode, then encode back";
  let s =
    {|{"id":"i","name":"new.example.com","type":"NEWTYPE","content":"something","proxiable":false,"proxied":false,"ttl":1,"settings":{},"meta":{},"comment":null,"tags":[],"created_on":"2014-01-01T05:20:00.12345+01:00","modified_on":"2014-01-01T05:20:00Z"}|}
  in
  match Jsont_bytesrw.decode_string Dns_record_response.jsont s with
  | Ok r ->
      print_endline
        ("  "
        ^ Result.get_ok
            (Jsont_bytesrw.encode_string Dns_record_response.jsont r))
  | Error e -> print_endline ("  ERROR: " ^ e)
