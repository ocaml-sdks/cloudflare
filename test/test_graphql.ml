(* Cloudflare_graphql: the document of a typed query, the decoding of a
   response shaped as Cloudflare's (errors: null, path: null, a string
   index), and the retry rules on GraphQL and REST failures. The account
   tag, the zone tag and the Worker's name are placeholders. *)

open Graphql_select
module R = Cloudflare_runtime
module G = Cloudflare_graphql
module W = G.Workers_invocations

let per_day =
  let open Selection in
  let+ day = W.dimensions W.Dimensions.date
  and+ script = W.dimensions W.Dimensions.script_name
  and+ requests = W.sum W.Sum.requests in
  (day, script, requests)

let q =
  let open Selection in
  let+ rows =
    G.Query.viewer
      (G.Viewer.account ~account_tag:"ACCOUNT"
         (G.Account.workers_invocations ~limit:100
            ~filter:(W.filter ~date_geq:(2026, 12, 1) ())
            ~order_by:[ `Date_asc ] per_day))
  and+ cost = G.Query.cost in
  (rows, cost)

let show_rows = function
  | Some (Some rows) ->
      String.concat "; "
        (List.map
           (fun (day, script, requests) ->
             Printf.sprintf "%s %s %s"
               (match day with Some (y, m, d) -> Printf.sprintf "%04d-%02d-%02d" y m d | None -> "-")
               (Option.value script ~default:"-")
               (match requests with Some n -> Int64.to_string n | None -> "-"))
           rows)
  | Some None -> "no such account"
  | None -> "no viewer"

let () =
  let req = Query.request q in
  print_endline req.query;
  print_endline (Result.get_ok (Jsont_bytesrw.encode_string Jsont.json (Request.to_json req)))

module H = G.Http_requests_1d

let zone_q =
  let open Selection in
  G.Query.viewer
    (G.Viewer.zone ~zone_tag:"ZONE"
       (G.Zone.http_requests_1d ~limit:7
          ~filter:(H.filter ~date_geq:(2026, 11, 27) ~date_leq:(2026, 12, 3) ())
          ~order_by:[ `Sum_requests_desc ]
          (let+ day = H.dimensions H.Dimensions.date
           and+ requests = H.sum H.Sum.requests
           and+ cached = H.sum H.Sum.cached_requests
           and+ uniques = H.uniq H.Uniq.uniques in
           (day, requests, cached, uniques))))

let () =
  let req = Query.request zone_q in
  print_endline req.query;
  print_endline (Result.get_ok (Jsont_bytesrw.encode_string Jsont.json (Request.to_json req)));
  let body =
    {|{"data":{"viewer":{"zones":[{"httpRequests1dGroups":[{"dimensions":{"date":"2026-12-02"},"sum":{"requests":170,"cachedRequests":12},"uniq":{"uniques":9}}]}]}},"errors":null}|}
  in
  let opt = function Some n -> Int64.to_string n | None -> "-" in
  match R.Retry.decode ~rules:R.Api.retry_rules ~now:0. ~headers:[] (G.query zone_q) ~status:200 body with
  | `Ok (Ok (Some (Some days))) ->
      List.iter
        (fun (day, requests, cached, uniques) ->
          Printf.printf "zone: %s requests %s, cached %s, uniques %s\n"
            (match day with Some (y, m, d) -> Printf.sprintf "%04d-%02d-%02d" y m d | None -> "-")
            (opt requests) (opt cached) (opt uniques))
        days
  | `Ok (Ok _) -> print_endline "zone: none"
  | `Ok (Error e) -> Format.printf "zone: decoded with an error: %a@." Error.pp e
  | `Error (e, _) -> Format.printf "zone: failed: %a@." R.pp_error e

let decode status body =
  R.Retry.decode ~rules:R.Api.retry_rules ~now:0. ~headers:[] (G.query q) ~status body

let () =
  let ok =
    {|{"data":{"cost":1066666,"viewer":{"accounts":[{"workersInvocationsAdaptive":[{"dimensions":{"date":"2026-12-02","scriptName":"worker"},"sum":{"requests":1}},{"dimensions":{"date":"2026-12-03","scriptName":"worker"},"sum":{"requests":170}}]}]}},"errors":null}|}
  in
  (match decode 200 ok with
  | `Ok (Ok (rows, cost)) -> Printf.printf "decoded: %s; cost %Ld\n" (show_rows rows) cost
  | `Ok (Error e) -> Format.printf "decoded with an error: %a@." Error.pp e
  | `Error (e, _) -> Format.printf "failed: %a@." R.pp_error e);
  let no_account = {|{"data":{"cost":1,"viewer":{"accounts":[]}},"errors":null}|} in
  match decode 200 no_account with
  | `Ok (Ok (rows, _)) -> Printf.printf "no account: %s\n" (show_rows rows)
  | _ -> print_endline "no account: unexpected"

(* The retry rules' verdicts. *)
let () =
  let verdict status body =
    match R.Api.retry_rules.classify ~now:0. ~status ~headers:[] body with
    | R.Retry.Fail -> "fail"
    | Retry _ -> "retry"
    | Rate_limit _ -> "rate limit"
  in
  let budget =
    {|{"data":null,"errors":[{"extensions":{"code":"budget","timestamp":"2026-01-01T01:01:01Z"},"message":"Account ACCOUNT has exceeded its rate limit. Please try again after 5 minutes.","path":null}]}|}
  in
  let authz =
    {|{"data":null,"errors":[{"message":"authorization denied","path":["viewer","accounts","0","workersInvocationsAdaptive"],"extensions":{"code":"authz"}}]}|}
  in
  let depleted = {|{"data":null,"errors":[{"message":"rate limiter budget depleted, try again after 5 minutes","path":null}]}|} in
  let rest = {|{"success":false,"errors":[{"code":10000,"message":"Authentication error"}],"messages":[],"result":null}|} in
  List.iter
    (fun (name, status, body) -> Printf.printf "%s, %d: %s\n" name status (verdict status body))
    [
      ("budget", 200, budget);
      ("budget", 429, budget);
      ("budget depleted", 429, depleted);
      ("authz", 200, authz);
      ("authz", 403, authz);
      ("REST error", 200, rest);
      ("REST error", 400, rest);
      ("REST error", 429, rest);
    ];
  match decode 200 authz with
  | `Error (e, _) ->
      Format.printf "authz in a 200: %s@."
        (String.concat ", "
           (List.map
              (fun (e : Response.error) -> Option.value (Response.code e) ~default:"-" ^ ": " ^ e.message)
              (Graphql_select_openapi.errors e)))
  | _ -> print_endline "authz in a 200: decoded?"
