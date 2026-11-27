(* Same benchmark compiled with wasm_of_ocaml; adds the Brr paths that
   decode from JS values. *)
let () =
  let s = Dns.read_file Sys.argv.(1) in
  let js = Jstr.of_string s in
  let jv = Brr.Json.decode js |> Result.get_ok in
  let a = Result.get_ok (Jsont_bytesrw.decode_string Dns.Jsont_codec.response s) in
  let b = Result.get_ok (Jsont_brr.decode_jv Dns.Jsont_codec.response jv) in
  let c = Dns.Yojson_codec.decode_string s in
  assert (a = b && b = c);
  Printf.printf "wasm (%d bytes, %s)\n" (String.length s) (Dns.summary a);
  Dns.bench "jsont (bytesrw, from OCaml string)" (fun () ->
      Jsont_bytesrw.decode_string Dns.Jsont_codec.response s);
  Dns.bench "yojson (from OCaml string)" (fun () ->
      Dns.Yojson_codec.decode_string s);
  Dns.bench "yojson (from JS string: Jstr.to_string + parse)" (fun () ->
      Dns.Yojson_codec.decode_string (Jstr.to_string js));
  Dns.bench "jsont_brr (from JS string, JSON.parse incl.)" (fun () ->
      Jsont_brr.decode Dns.Jsont_codec.response js);
  Dns.bench "jsont_brr (from parsed JS value only)" (fun () ->
      Jsont_brr.decode_jv Dns.Jsont_codec.response jv);
  Dns.bench "JSON.parse alone" (fun () -> Brr.Json.decode js);

  (match Sys.argv with
  | [| _; _; gen_payload |] ->
      let g = Dns.read_file gen_payload in
      let gjs = Jstr.of_string g in
      let codec =
        match (Cloudflare_dns_records.Dns_records.list ~zone_id:"z" ()).response with
        | Cloudflare_runtime.Json t -> t
      in
      (match Jsont_brr.decode codec gjs with Ok _ -> () | Error e -> failwith (Jstr.to_string (Jv.Error.message e)));
      Dns.bench "generated jsont (bytesrw, from OCaml string)" (fun () ->
          Jsont_bytesrw.decode_string codec g);
      Dns.bench "generated jsont_brr (from JS string)" (fun () -> Jsont_brr.decode codec gjs);
      Dns.bench "yojson, same payload (from JS string)" (fun () ->
          Dns.Yojson_codec.decode_string (Jstr.to_string gjs))
  | _ -> ())
