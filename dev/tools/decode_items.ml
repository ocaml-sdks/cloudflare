(* decode_items FILE: decode each item of a saved "list zone settings"
   response separately, and report the ones that fail and why. *)
module S = Cloudflare_api_zones.Settings

let () =
  let s = In_channel.with_open_bin Sys.argv.(1) In_channel.input_all in
  let items =
    match Jsont_bytesrw.decode_string Jsont.json s with
    | Ok (Jsont.Object (mems, _)) -> (
        match List.find_opt (fun ((n, _), _) -> n = "result") mems with
        | Some (_, Jsont.Array (l, _)) -> l
        | _ -> [])
    | _ -> []
  in
  let failed = ref 0 in
  List.iter
    (fun j ->
      match Jsont.Json.decode S.List_result_item.jsont j with
      | Ok _ -> ()
      | Error e ->
          incr failed;
          let s = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j) in
          Printf.printf "FAIL %s\n     %s\n"
            (if String.length s > 110 then String.sub s 0 110 ^ "..." else s)
            (String.concat " | "
               (List.filter
                  (fun l ->
                    l <> "" && not (String.starts_with ~prefix:"File" l))
                  (String.split_on_char '\n' e))))
    items;
  Printf.printf "%d items, %d failed\n" (List.length items) !failed
