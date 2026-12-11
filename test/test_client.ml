(* Cloudflare_runtime's additions to Openapi_runtime and Openapi_runner
   (tested in openapi/): the base URL and User-Agent, credentials (from
   the environment too), settings, logs, and the envelope in errors. *)

module R = Cloudflare_runtime

let op ?headers () =
  R.make ~meth:`GET ~path:"/zones" ?headers ~response:R.Empty ()

let header name (r : R.http_request) = List.assoc_opt name r.headers
let show = function Some s -> s | None -> "-"

(* [default_user_agent] holds versions: replace it with a placeholder. *)
let ua s =
  let d = R.default_user_agent in
  let n = String.length d and m = String.length s in
  if m >= n && String.sub s (m - n) n = d then
    String.sub s 0 (m - n) ^ "<default>"
  else s

let user_agent () =
  print_endline "== User-Agent";
  Printf.printf "default_user_agent prefix: %b\n"
    (String.starts_with ~prefix:"cloudflare-ocaml/" R.default_user_agent);
  let auth = R.Token "t" in
  let r = R.to_http ~auth (op ()) in
  Printf.printf "default: %s %s\n" r.url (ua (show (header "User-Agent" r)));
  Printf.printf "app: %s\n"
    (ua
       (show
          (header "User-Agent"
             (R.to_http ~user_agent:"my-app/1.2" ~auth (op ())))));
  Printf.printf "Api: %s, %b\n" (show R.Api.base_url)
    (R.Api.user_agent = R.default_user_agent)

let auth_headers () =
  print_endline "== Auth headers";
  List.iter
    (fun (name, auth) ->
      let r = R.to_http ~auth (op ()) in
      let hs = List.filter (fun (k, _) -> k <> "User-Agent") r.headers in
      Printf.printf "%s: %s\n" name
        (String.concat ", " (List.map (fun (k, v) -> k ^ "=" ^ v) hs)))
    [
      ("token", R.Token "tok");
      ("key", R.key ~email:"a@example.com" ~key:"k");
      ("service key", R.service_key "v1.0-sk");
    ]

let getenv vars name = List.assoc_opt name vars

let pp_auth = function
  | None -> "none"
  | Some (R.Token t) -> "Token " ^ t
  | Some (R.Headers h) ->
      "Headers " ^ String.concat ", " (List.map (fun (k, v) -> k ^ "=" ^ v) h)

let auth_from_env () =
  print_endline "== Auth.from_env";
  List.iter
    (fun vars ->
      Printf.printf "%s\n" (pp_auth (R.Auth.from_env ~getenv:(getenv vars) ())))
    [
      [];
      [ ("CLOUDFLARE_API_TOKEN", "tok") ];
      [ ("CLOUDFLARE_API_KEY", "k"); ("CLOUDFLARE_EMAIL", "a@example.com") ];
      [ ("CLOUDFLARE_API_KEY", "k") ];
      [ ("CLOUDFLARE_API_USER_SERVICE_KEY", "sk") ];
      [
        ("CLOUDFLARE_API_TOKEN", "tok");
        ("CLOUDFLARE_API_KEY", "k");
        ("CLOUDFLARE_EMAIL", "a@example.com");
      ];
      [ ("CLOUDFLARE_API_TOKEN", "") ];
    ]

let config () =
  print_endline "== Config.from_env";
  let c =
    R.Config.from_env
      ~getenv:
        (getenv
           [
             ("CLOUDFLARE_API_TOKEN", "tok");
             ("CLOUDFLARE_BASE_URL", "http://localhost:8787");
           ])
      ~timeout:5. ~user_agent:"app/1" ~log:ignore ()
  in
  Printf.printf "%s, %s, %.0fs, %s, log %b\n" (pp_auth (Some c.auth))
    (show c.base_url) c.timeout (show c.user_agent) (c.log <> None);
  let r =
    R.to_http ?base_url:c.base_url ?user_agent:c.user_agent ~auth:c.auth (op ())
  in
  Printf.printf "%s %s\n" r.meth r.url;
  match R.Config.from_env ~getenv:(getenv []) () with
  | _ -> print_endline "no credentials: accepted?"
  | exception Failure _ -> print_endline "no credentials: Failure"

let log () =
  print_endline "== Log";
  List.iter
    (fun level ->
      let vars =
        match level with None -> [] | Some l -> [ ("CLOUDFLARE_LOG", l) ]
      in
      Printf.printf "CLOUDFLARE_LOG=%s: %b\n" (show level)
        (R.Log.from_env ~getenv:(getenv vars) () <> None))
    [ None; Some "debug"; Some "info"; Some "off" ]

(* The envelope: a result that does not decode, an error list. *)
let errors () =
  print_endline "== Errors";
  let op =
    R.make ~meth:`GET ~path:"/x"
      ~response:(R.Json (R.result_jsont Jsont.int))
      ()
  in
  (match
     R.of_http op ~status:200
       {|{"success":true,"errors":[],"messages":[],"result":"no"}|}
   with
  | Error (R.Unexpected { reason; _ }) -> Printf.printf "result: %s\n" reason
  | _ -> print_endline "decoded?!");
  match
    R.of_http op ~status:400
      {|{"success":false,"errors":[{"code":10013,"message":"namespace not found"}],"messages":[]}|}
  with
  | Error e -> Format.printf "%a@." R.pp_error e
  | Ok _ -> print_endline "no error?!"

let () =
  user_agent ();
  auth_headers ();
  auth_from_env ();
  config ();
  log ();
  errors ()
