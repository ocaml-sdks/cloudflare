(* The example of Cloudflare_graphql's documentation, run live; prints how
   many rows, Workers and requests came back, and the cost and budget; then
   how many days and requests a zone's daily traffic has, its requests of
   the last day by status, and its firewall's events. *)

open Graphql_select
module G = Cloudflare_graphql
module W = G.Account_workers_invocations_adaptive
module Graphql = Graphql_select_openapi.Make (Cloudflare_lwt.Runner)

let per_day =
  let open Selection in
  let+ day = W.dimensions G.Account_workers_invocations_adaptive_dimensions.date
  and+ script = W.dimensions G.Account_workers_invocations_adaptive_dimensions.script_name
  and+ requests = W.sum G.Account_workers_invocations_adaptive_sum.requests in
  (day, script, requests)

(* A week ago: the dataset keeps 31 days. *)
let since = Ptime.to_date (Option.get (Ptime.of_float_s (Unix.gettimeofday () -. (7. *. 86400.))))

let q ~account_tag =
  let open Selection in
  let+ rows =
    G.Query.viewer
      (G.Viewer.accounts
         ~filter:(G.Account_filter_input_object.make ~account_tag ())
         (G.Account.workers_invocations_adaptive ~limit:100
            ~filter:
              G.Account_workers_invocations_adaptive_filter_input_object.(
                make [ G.Filter.geq date since; G.Filter.in_ is_preview [ 0; 1 ] ])
            ~order_by:[ G.Order.asc G.Account_workers_invocations_adaptive_order_by.date ]
            per_day))
  and+ cost = G.Query.cost
  and+ budget = G.Query.viewer G.Viewer.budget in
  (rows, cost, budget)

(* The requests of KV and R2 each day, in one query: the datasets of
   gen/graphql.keep beyond the Workers' invocations. *)
let storage_q ~account_tag =
  let open Selection in
  let kv =
    G.Account.kv_operations_adaptive_groups ~limit:100
      ~filter:G.Account_kv_operations_adaptive_groups_filter_input_object.(make [ G.Filter.geq date since ])
      (let+ day = G.Account_kv_operations_adaptive_groups.dimensions G.Account_kv_operations_adaptive_groups_dimensions.date
       and+ n = G.Account_kv_operations_adaptive_groups.sum G.Account_kv_operations_adaptive_groups_sum.requests in
       (day, n))
  and r2 =
    G.Account.r2_operations_adaptive_groups ~limit:100
      ~filter:G.Account_r2_operations_adaptive_groups_filter_input_object.(make [ G.Filter.geq date since ])
      (let+ day = G.Account_r2_operations_adaptive_groups.dimensions G.Account_r2_operations_adaptive_groups_dimensions.date
       and+ n = G.Account_r2_operations_adaptive_groups.sum G.Account_r2_operations_adaptive_groups_sum.requests in
       (day, n))
  in
  G.Query.viewer
    (G.Viewer.accounts
       ~filter:(G.Account_filter_input_object.make ~account_tag ())
       (let+ kv = kv and+ r2 = r2 in
        (kv, r2)))

module H = G.Zone_http_requests1d_groups

let zone_q ~zone_tag =
  let open Selection in
  G.Query.viewer
    (G.Viewer.zones
       ~filter:(G.Zone_filter_input_object.make ~zone_tag ())
       (G.Zone.http_requests1d_groups ~limit:10
          ~filter:G.Zone_http_requests1d_groups_filter_input_object.(make [ G.Filter.geq date since ])
          ~order_by:[ G.Order.asc G.Zone_http_requests1d_groups_order_by.date ]
          (let+ day = H.dimensions G.Zone_http_requests1d_groups_dimensions.date
           and+ requests = H.sum G.Zone_http_requests1d_groups_sum.requests
           and+ uniques = H.uniq G.Zone_http_requests1d_groups_uniq.uniques in
           (day, requests, uniques))))

(* The zone's traffic of the last day by status, the most frequent first,
   and its firewall's events: the adaptive datasets, which cover a day at
   most on some plans. *)
let day_ago = Option.get (Ptime.of_float_s (Unix.gettimeofday () -. 86400. +. 60.))

module A = G.Zone_http_requests_adaptive_groups
module E = G.Zone_firewall_events_adaptive

let zone_detail_q ~zone_tag =
  let open Selection in
  G.Query.viewer
    (G.Viewer.zones
       ~filter:(G.Zone_filter_input_object.make ~zone_tag ())
       (let+ statuses =
          G.Zone.http_requests_adaptive_groups ~limit:10
            ~filter:G.Zone_http_requests_adaptive_groups_filter_input_object.(make [ G.Filter.geq datetime day_ago ])
            ~order_by:[ G.Order.desc G.Zone_http_requests_adaptive_groups_order_by.count ]
            (let+ status = A.dimensions G.Zone_http_requests_adaptive_groups_dimensions.edge_response_status
             and+ count = A.count in
             (status, count))
        and+ events =
          G.Zone.firewall_events_adaptive ~limit:10
            ~filter:G.Zone_firewall_events_adaptive_filter_input_object.(make [ G.Filter.geq datetime day_ago ])
            ~order_by:[ G.Order.desc G.Zone_firewall_events_adaptive_order_by.datetime ]
            (let+ action = E.action and+ at = E.datetime in
             (action, at))
        in
        (statuses, events)))

let () =
  let account_tag = Sys.getenv "CLOUDFLARE_ACCOUNT_ID" in
  let client = Cloudflare_lwt.Client.from_env () in
  Lwt_main.run
    (let open Lwt.Syntax in
     let* r = Graphql.run client (G.query (q ~account_tag)) in
     (match r with
     | Ok (Some [ rows ], cost, budget) ->
         let scripts = List.sort_uniq compare (List.filter_map (fun (_, s, _) -> s) rows) in
         let requests = List.fold_left (fun acc (_, _, n) -> Int64.add acc (Option.value n ~default:0L)) 0L rows in
         let dated = List.for_all (fun (d, _, _) -> d <> None) rows in
         Printf.printf "rows %d, workers %d, requests %Ld, all dated %b, cost > 0 %b, budget %s\n" (List.length rows)
           (List.length scripts) requests dated (cost > 0L)
           (match budget with Some b when b > 0L -> "> 0" | Some _ -> "0" | None -> "none")
     | Ok (Some [], _, _) -> print_endline "no such account"
     | Ok (Some _, _, _) -> print_endline "several accounts?!"
     | Ok (None, _, _) -> print_endline "no viewer"
     | Error e -> Format.printf "failure: %a@." Graphql_select_openapi.pp_failure e);
     (* A zone's daily traffic, if CLOUDFLARE_ZONE_ID is set. *)
     let* () =
       match Sys.getenv_opt "CLOUDFLARE_ZONE_ID" with
       | None -> Lwt.return (print_endline "zone: CLOUDFLARE_ZONE_ID unset")
       | Some zone_tag -> (
           let+ r = Graphql.run client (G.query (zone_q ~zone_tag)) in
           match r with
           | Ok (Some [ days ]) ->
               let requests = List.fold_left (fun acc (_, n, _) -> Int64.add acc (Option.value n ~default:0L)) 0L days in
               let dated = List.for_all (fun (d, _, _) -> d <> None) days in
               let visitors = List.exists (fun (_, _, u) -> match u with Some u -> u > 0L | None -> false) days in
               Printf.printf "zone: days %d, requests %Ld, all dated %b, visitors %b\n" (List.length days) requests dated
                 visitors
           | Ok (Some []) -> print_endline "zone: no such zone"
           | Ok (Some _) -> print_endline "zone: several zones?!"
           | Ok None -> print_endline "zone: no viewer"
           | Error e -> Format.printf "zone: %a@." Graphql_select_openapi.pp_failure e)
     in
     let* () =
       match Sys.getenv_opt "CLOUDFLARE_ZONE_ID" with
       | None -> Lwt.return_unit
       | Some zone_tag -> (
           let+ r = Graphql.run client (G.query (zone_detail_q ~zone_tag)) in
           match r with
           | Ok (Some [ (statuses, events) ]) ->
               let counts = List.map snd statuses in
               Printf.printf "zone, last day: statuses %d, most frequent first %b; firewall events %d, recent %b\n"
                 (List.length statuses)
                 (List.sort (fun a b -> compare b a) counts = counts)
                 (List.length events)
                 (List.for_all (fun (_, at) -> Ptime.is_later at ~than:day_ago || Ptime.equal at day_ago) events)
           | Ok _ -> print_endline "zone, last day: no zone"
           | Error e -> Format.printf "zone, last day: %a@." Graphql_select_openapi.pp_failure e)
     in
     (* KV and R2. *)
     let* () =
       let+ r = Graphql.run client (G.query (storage_q ~account_tag)) in
       let total l = List.fold_left (fun acc (_, n) -> Int64.add acc (Option.value n ~default:0L)) 0L l in
       let dated l = List.for_all (fun (d, _) -> d <> None) l in
       match r with
       | Ok (Some [ (kv, r2) ]) ->
           Printf.printf "kv: groups %d, all dated %b, requests > 0 %b; r2: groups %d, all dated %b, requests > 0 %b\n"
             (List.length kv) (dated kv) (total kv > 0L) (List.length r2) (dated r2) (total r2 > 0L)
       | Ok _ -> print_endline "kv, r2: no account"
       | Error e -> Format.printf "kv, r2: %a@." Graphql_select_openapi.pp_failure e
     in
     (* An account that is not the token's: a GraphQL error, not a
        decoding failure. *)
     let+ r = Graphql.run client (G.query (q ~account_tag:"0000000000000000000000000000000a")) in
     match r with
     | Ok (Some [], _, _) -> print_endline "other account: none"
     | Ok _ -> print_endline "other account: data?"
     | Error e -> Format.printf "other account: %a@." Graphql_select_openapi.pp_failure e)
