let () =
  let s = Dns.read_file Sys.argv.(1) in
  let j = Result.get_ok (Jsont_bytesrw.decode_string Dns.Jsont_codec.response s) in
  let y = Dns.Yojson_codec.decode_string s in
  assert (j = y);
  Printf.printf "native (%d bytes, %s)\n" (String.length s) (Dns.summary j);
  Dns.bench "jsont (bytesrw, from string)" (fun () ->
      Jsont_bytesrw.decode_string Dns.Jsont_codec.response s);
  Dns.bench "yojson (from string + tree walk)" (fun () ->
      Dns.Yojson_codec.decode_string s);

  (* The generated codec (21-case union, tag not first). Needs a payload
     without "comment": null, which the spec does not allow. *)
  (match Sys.argv with
  | [| _; _; gen_payload |] ->
      let g = Dns.read_file gen_payload in
      let codec =
        match (Cloudflare_dns_records.Dns_records.list ~zone_id:"z" ()).response with
        | Cloudflare_runtime.Json t -> t
      in
      (match Jsont_bytesrw.decode_string codec g with
      | Ok _ -> ()
      | Error e -> failwith e);
      Dns.bench "generated jsont (bytesrw, from string)" (fun () ->
          Jsont_bytesrw.decode_string codec g);
      Dns.bench "hand-written jsont, same payload" (fun () ->
          Jsont_bytesrw.decode_string Dns.Jsont_codec.response g);
      Dns.bench "yojson, same payload" (fun () -> Dns.Yojson_codec.decode_string g)
  | _ -> ())
