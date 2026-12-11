(* Requests with multipart/form-data and application/x-www-form-urlencoded
   bodies (no network). With a directory argument, also writes each request
   as a MIME message (Content-Type header, blank line, body), to check the
   encoding with another parser. *)

module R = Cloudflare_runtime
module Mp = Cloudflare_runtime.Multipart

let auth = R.Token "TOKEN"

(* Printable: non-ASCII and control bytes escaped, lines split at CRLF. *)
let show body =
  let esc s =
    String.concat ""
      (List.map
         (fun c ->
           if c >= ' ' && c <= '~' then String.make 1 c
           else Printf.sprintf "\\x%02x" (Char.code c))
         (List.of_seq (String.to_seq s)))
  in
  let lines = Str.split_delim (Str.regexp_string "\r\n") body in
  String.concat "" (List.map (fun l -> "  | " ^ esc l ^ "\n") lines)

let is_hex_boundary b =
  String.length b = 46
  && String.starts_with ~prefix:"ocaml-openapi-" b
  && String.for_all
       (fun c -> (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))
       (String.sub b 14 32)

let boundary_placeholder = "ocaml-openapi-00000000000000000000000000000000"

let normalize_boundary ~ct body =
  let prefix = "multipart/form-data; boundary=" in
  if String.starts_with ~prefix ct then (
    let b =
      String.sub ct (String.length prefix)
        (String.length ct - String.length prefix)
    in
    if not (is_hex_boundary b) then failwith ("bad boundary: " ^ b);
    let rep = Str.global_replace (Str.regexp_string b) boundary_placeholder in
    (rep ct, rep body))
  else (ct, body)

let print ?dir name op =
  let r = R.to_http ~auth op in
  let ct_raw =
    Option.value (List.assoc_opt "Content-Type" r.headers) ~default:""
  in
  let body_raw = Option.value r.body ~default:"" in
  let ct_norm, body = normalize_boundary ~ct:ct_raw body_raw in
  Printf.printf "== %s\n%s %s\n" name r.meth r.url;
  (* The User-Agent (with the OCaml version) is checked in test_client. *)
  List.iter
    (fun (k, v) ->
      if k <> "User-Agent" then
        Printf.printf "%s: %s\n" k (if k = "Content-Type" then ct_norm else v))
    r.headers;
  Printf.printf "body (%d bytes, lines ending with CRLF):\n%s"
    (String.length body) (show body);
  Option.iter
    (fun dir ->
      Out_channel.with_open_bin
        (Filename.concat dir (name ^ ".eml"))
        (fun oc ->
          Printf.fprintf oc "Content-Type: %s\r\n\r\n%s" ct_raw body_raw))
    dir

let () =
  let dir = if Array.length Sys.argv > 1 then Some Sys.argv.(1) else None in
  (* Workers: upload a module Worker. Module parts are named by their
     filename, which [main_module] references. *)
  let metadata =
    Result.get_ok
      (Jsont_bytesrw.decode_string
         Cloudflare_api_workers.Legacy.Scripts.Update_multipart_body_metadata
         .jsont
         {|{"main_module": "worker.js", "compatibility_date": "2026-11-01", "bindings": [{"type": "plain_text", "name": "GREETING", "text": "Hello"}]}|})
  in
  let worker =
    Cloudflare_api_workers.Legacy.Scripts.update_multipart
      ~account_id:"0123abcd" ~script_name:"my-worker"
      ~body:
        {
          metadata;
          files =
            [
              Mp.file ~filename:"worker.js"
                ~content_type:"application/javascript+module"
                "import { greet } from \"./lib/greet.js\";\r\n\
                 export default { fetch: () => new Response(greet()) };";
              Mp.file ~filename:"lib/greet.js"
                ~content_type:"application/javascript+module"
                "export const greet = () => \"Hello\";\n";
              (* Bytes: NUL, CR, LF, and a line that looks like a boundary. *)
              Mp.file ~filename:"add.wasm" ~content_type:"application/wasm"
                "\000asm\001\000\000\000\r\n--\r\n\255";
            ];
        }
      ()
  in
  print ?dir "workers_upload" worker;
  (* Images: a file, text fields and a JSON field. *)
  let image =
    Cloudflare_api_images.create ~account_id:"0123abcd"
      ~body:
        {
          file =
            Some
              (Mp.file ~filename:"logo \"v2\".png" ~content_type:"image/png"
                 "\137PNG\r\n\026\n\000\000");
          id = Some "logos/v2";
          metadata =
            Some
              (Jsont.Json.object'
                 [
                   Jsont.Json.mem (Jsont.Json.name "team")
                     (Jsont.Json.string "web");
                 ]);
          require_signed_urls = Some true;
          creator = None;
          url = None;
        }
      ()
  in
  print ?dir "images_create" image;
  (* DNS: import a BIND file, given as a file part. *)
  let import =
    Cloudflare_api_dns.Records.import ~zone_id:"z"
      ~body:
        {
          file =
            Mp.file ~filename:"zone.txt" "www.example.com. 300 IN A 192.0.2.1\n";
          proxied = Some "true";
        }
      ()
  in
  print ?dir "dns_import" import;
  (* Several files in parts with the same name. *)
  let md =
    Cloudflare_api_ai.to_markdown ~account_id:"0123abcd"
      ~body:
        {
          files =
            [
              Mp.file ~filename:"a.html" ~content_type:"text/html" "<p>A</p>";
              Mp.file ~filename:"b.csv" "x,y\n1,2\n";
            ];
        }
      ()
  in
  print ?dir "ai_to_markdown" md;
  (* Boundaries are random 128-bit hex strings and never occur inside any part. *)
  let first, _ = Mp.encode [] in
  let b0 = List.nth (String.split_on_char '=' first) 1 in
  let ct, body = Mp.encode [ Mp.text "a" ("x--" ^ b0 ^ "\r\n") ] in
  let b1 = List.nth (String.split_on_char '=' ct) 1 in
  Printf.printf "== boundary\nvalid: %b; distinct: %b; %d occurrences of it\n"
    (is_hex_boundary b0 && is_hex_boundary b1)
    (b1 <> b0)
    (List.length (Str.split_delim (Str.regexp_string b1) body) - 1);
  (* Invalid CRLF in part Content-Type is rejected. *)
  let crlf_rejected =
    try
      ignore
        (Mp.encode
           [ ("f", Mp.file ~content_type:"text/plain\r\nX-Injected: 1" "body") ]);
      false
    with Invalid_argument _ -> true
  in
  Printf.printf "crlf content_type rejected: %b\n" crlf_rejected;
  (* The one application/x-www-form-urlencoded body. *)
  let logo =
    Cloudflare_api_brand_protection.Logos.create_from_images
      ~account_id:"0123abcd" ~tag:"brand" ~threshold:0.5
      ~body:{ image = Some "a b&c=d/\xff" }
      ()
  in
  let r = R.to_http ~auth logo in
  Printf.printf "== brand_protection_logo\n%s %s\n" r.meth r.url;
  (* The User-Agent (with the OCaml version) is checked in test_client. *)
  List.iter
    (fun (k, v) -> if k <> "User-Agent" then Printf.printf "%s: %s\n" k v)
    r.headers;
  Printf.printf "%s\n" (Option.value r.body ~default:"(no body)")
