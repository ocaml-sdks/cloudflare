(* Pagination: the next page from what a response says (result_info, in its
   different shapes) and what the operation accepts (its paging). *)

module R = Cloudflare_runtime

let envelope ?(items = "[]") info =
  Printf.sprintf
    {|{"success":true,"errors":[],"messages":[],"result":%s,"result_info":%s}|}
    items info

let show name (op : _ R.page R.op) body =
  match R.of_http op ~status:200 body with
  | Error e -> Format.printf "%s: decode error: %a@." name R.pp_error e
  | Ok page -> (
      match R.next_page op page with
      | None -> Printf.printf "%s: last page\n" name
      | Some next ->
          Printf.printf "%s: next page with %s\n" name
            (String.concat "&"
               (List.map (fun (k, v) -> k ^ "=" ^ v) next.query))
      | exception Invalid_argument m ->
          Printf.printf "%s: Invalid_argument %S\n" name m)

let paging_of name (op : _ R.op) =
  let o = function Some s -> s | None -> "-" in
  Printf.printf "%s accepts: cursor %s, page %s, offset %s\n" name
    (o op.paging.cursor_param) (o op.paging.page_param)
    (o op.paging.offset_param)

let manual paging =
  R.make ~meth:`GET ~path:"/items" ~paging
    ~response:(R.Json (R.page_jsont Jsont.int))
    ()

let none =
  {
    R.cursor_param = None;
    page_param = None;
    offset_param = None;
    backward = None;
  }

let default_page =
  {
    R.cursor_param = None;
    page_param = Some "page";
    offset_param = None;
    backward = None;
  }

let () =
  (* Generated operations: what they accept. *)
  let rulesets =
    Cloudflare_api_rulesets.list ~account_or_zone:Zones ~account_or_zone_id:"z"
      ()
  in
  let orgs = Cloudflare_api_organizations.list () in
  let records = Cloudflare_api_dns.Records.list ~zone_id:"z" () in
  paging_of "rulesets list" rulesets;
  paging_of "organizations list" orgs;
  paging_of "DNS records list" records;
  (* Cursor shapes. *)
  show "rulesets, cursors.after" rulesets
    (envelope {|{"cursors":{"after":"NEXT"}}|});
  show "rulesets, no cursor" rulesets (envelope {|{"cursors":{}}|});
  show "organizations, next_page_token" orgs
    (envelope {|{"next_page_token":"T2","total_size":10}|});
  show "organizations, empty token" orgs
    (envelope {|{"next_page_token":"","total_size":10}|});
  show "next_cursor"
    (manual { none with cursor_param = Some "cursor" })
    (envelope {|{"next_cursor":"C2","count":2}|});
  show "same cursor again (the same request, which follow_page refuses)"
    {
      (manual { none with cursor_param = Some "cursor" }) with
      query = [ ("cursor", "C2") ];
    }
    (envelope {|{"cursor":"C2"}|});
  (* Page numbers. The DNS records spec declares a cursor, but the API
     answers with page numbers. *)
  show "DNS records, pages 1/3" records
    (envelope
       {|{"page":1,"per_page":20,"count":20,"total_count":45,"total_pages":3}|});
  show "DNS records, page 3/3" records
    (envelope
       {|{"page":3,"per_page":20,"count":5,"total_count":45,"total_pages":3}|});
  show "page, per_page and total_count" (manual default_page)
    (envelope {|{"page":2,"per_page":20,"total_count":45}|});
  show "page, full, no totals" (manual default_page)
    (envelope ~items:"[1,2]" {|{"page":1,"per_page":2,"count":2}|});
  show "page, short, no totals" (manual default_page)
    (envelope ~items:"[1]" {|{"page":4,"per_page":2,"count":1}|});
  (* Offsets. *)
  let offsets = manual { none with offset_param = Some "offset" } in
  show "offset 0 of 5" offsets
    (envelope ~items:"[1,2]" {|{"count":2,"limit":2,"offset":0,"total":5}|});
  show "offset 4 of 5"
    { offsets with query = [ ("offset", "4") ] }
    (envelope ~items:"[5]" {|{"count":1,"limit":2,"offset":4,"total":5}|});
  (* No paging parameter (e.g. a search paginated in its body). *)
  show "no paging, one page" (manual none)
    (envelope {|{"page":1,"per_page":20,"total_pages":1}|});
  show "no paging, more pages" (manual none)
    (envelope {|{"page":1,"per_page":20,"total_pages":3}|});
  show "no result_info members" (manual none) (envelope {|{}|})
