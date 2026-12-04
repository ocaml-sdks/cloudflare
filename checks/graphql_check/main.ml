(* The example of Cloudflare_graphql's documentation, run live; prints how
   many rows, Workers and requests came back, and the cost and budget. *)

open Graphql_select
module G = Cloudflare_graphql
module W = G.Workers_invocations
module Graphql = Graphql_select_openapi.Make (Cloudflare_lwt.Runner)

let per_day =
  let open Selection in
  let+ day = W.dimensions W.Dimensions.date
  and+ script = W.dimensions W.Dimensions.script_name
  and+ requests = W.sum W.Sum.requests in
  (day, script, requests)

(* A week ago: the dataset keeps 31 days. *)
let since = Ptime.to_date (Option.get (Ptime.of_float_s (Unix.gettimeofday () -. (7. *. 86400.))))

let q ~account_tag =
  let open Selection in
  let+ rows =
    G.Query.viewer
      (G.Viewer.account ~account_tag
         (G.Account.workers_invocations ~limit:100
            ~filter:(W.filter ~date_geq:since ())
            ~order_by:[ `Date_asc ] per_day))
  and+ cost = G.Query.cost
  and+ budget = G.Query.viewer G.Viewer.budget in
  (rows, cost, budget)

let () =
  let account_tag = Sys.getenv "CLOUDFLARE_ACCOUNT_ID" in
  let client = Cloudflare_lwt.Client.from_env () in
  Lwt_main.run
    (let open Lwt.Syntax in
     let* r = Graphql.run client (G.query (q ~account_tag)) in
     (match r with
     | Ok (Some (Some rows), cost, budget) ->
         let scripts = List.sort_uniq compare (List.filter_map (fun (_, s, _) -> s) rows) in
         let requests = List.fold_left (fun acc (_, _, n) -> Int64.add acc (Option.value n ~default:0L)) 0L rows in
         let dated = List.for_all (fun (d, _, _) -> d <> None) rows in
         Printf.printf "rows %d, workers %d, requests %Ld, all dated %b, cost > 0 %b, budget %s\n" (List.length rows)
           (List.length scripts) requests dated (cost > 0L)
           (match budget with Some b when b > 0L -> "> 0" | Some _ -> "0" | None -> "none")
     | Ok (Some None, _, _) -> print_endline "no such account"
     | Ok (None, _, _) -> print_endline "no viewer"
     | Error e -> Format.printf "failure: %a@." Graphql_select_openapi.pp_failure e);
     (* A dataset the token cannot read: the zone one. Here, an account
        that is not the token's: a GraphQL error, not a decoding failure. *)
     let+ r = Graphql.run client (G.query (q ~account_tag:"0000000000000000000000000000000a")) in
     match r with
     | Ok (Some None, _, _) -> print_endline "other account: none"
     | Ok _ -> print_endline "other account: data?"
     | Error e -> Format.printf "other account: %a@." Graphql_select_openapi.pp_failure e)
