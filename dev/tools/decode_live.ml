open Cloudflare_api_dns.Records

type any_op = Op : 'a Cloudflare_runtime.op -> any_op

let ops =
  [
    ("list", Op (list ~zone_id:"z" ()));
    ("get", Op (get ~zone_id:"z" ~dns_record_id:"r" ()));
    ("scan_list", Op (scan_list ~zone_id:"z" ()));
    ("export", Op (export ~zone_id:"z" ()));
  ]

let () =
  let name = Sys.argv.(1) and file = Sys.argv.(2) in
  let s = In_channel.with_open_bin file In_channel.input_all in
  let (Op op) = List.assoc name ops in
  let result =
    match op.response with
    | Cloudflare_runtime.Json t ->
        Result.map (fun _ -> ()) (Jsont_bytesrw.decode_string ~file t s)
    | Cloudflare_runtime.Text | Cloudflare_runtime.Empty
    | Cloudflare_runtime.Exists | Cloudflare_runtime.Raw
    | Cloudflare_runtime.Link_page _ ->
        Ok ()
  in
  match result with
  | Ok () -> Printf.printf "%-10s %-18s ok\n" name (Filename.basename file)
  | Error e ->
      let first = List.hd (String.split_on_char '\n' e) in
      Printf.printf "%-10s %-18s ERROR: %s\n" name (Filename.basename file)
        first
