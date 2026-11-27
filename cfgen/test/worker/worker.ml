(* A Worker using the generated bindings, compiled with wasm_of_ocaml.
   - [/]: decode a fixture with the generated codecs (no network).
   - [/live?zone=ZONE_ID]: list the zone's DNS records through the [fetch]
     transport. The API token is taken from the request's Authorization
     header, so that it is never stored with the Worker. *)

open Brr
open Brr_io
module R = Cloudflare_runtime
module Dns = Cloudflare_dns_records.Dns_records

let text_response ?(status = 200) s =
  let init = Fetch.Response.init ~status () in
  Fetch.Response.v ~init ~body:(Fetch.Body.of_jstr (Jstr.v s)) ()

let describe (r : Dns.Dns_record_response.t) =
  let kind = match r.type_ with A _ -> "A" | MX _ -> "MX" | CNAME _ -> "CNAME" | CAA _ -> "CAA" | NS _ -> "NS" | Other _ -> "Other" | _ -> "?" in
  Printf.sprintf "%s %s" kind r.name

let fixture () =
  let op = Dns.list ~zone_id:"z" () in
  let (R.Json t) = op.response in
  match Jsont_bytesrw.decode_string t Fixture.list_response with
  | Ok page -> "fixture: " ^ String.concat ", " (List.map describe page.items) ^ "\n"
  | Error e -> "fixture decode error: " ^ e ^ "\n"

let live req =
  let req = Fetch.Request.of_jv req in
  let params = Uri.query_params (Uri.v (Fetch.Request.url req)) in
  match
    ( Uri.Params.find (Jstr.v "zone") params,
      Fetch.Headers.find (Jstr.v "authorization") (Fetch.Request.headers req) )
  with
  | Some zone, Some authz when Jstr.starts_with ~prefix:(Jstr.v "Bearer ") authz ->
      let token = Jstr.to_string (Jstr.slice ~start:7 authz) in
      let op = Dns.list ~zone_id:(Jstr.to_string zone) ~per_page:2. () in
      Fut.map
        (function
          | Ok records ->
              text_response
                (Printf.sprintf "live: %d records (2 per page): %s\n" (List.length records)
                   (String.concat ", " (List.map describe records)))
          | Error e -> text_response ~status:502 (Format.asprintf "live: %a\n" R.pp_error e))
        (Cloudflare_brr.all ~auth:(R.Token token) op)
  | _ -> Fut.return (text_response ~status:400 "need ?zone= and a Bearer token\n")

let handle req _env _ctx =
  let url = Uri.v (Fetch.Request.url (Fetch.Request.of_jv req)) in
  let res =
    match Jstr.to_string (Uri.path url) with
    | "/live" -> live req
    | _ -> Fut.return (text_response (fixture ()))
  in
  Fut.to_promise ~ok:Fetch.Response.to_jv (Fut.map Result.ok res)

let () =
  ignore
    (Jv.call Jv.global "__ocaml_register"
       [| Jv.obj [| ("fetch", Jv.callback ~arity:3 (fun r e c -> handle r e c)) |] |])
