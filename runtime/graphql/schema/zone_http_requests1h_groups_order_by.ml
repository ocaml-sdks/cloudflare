(** The enum [ZoneHttpRequests1hGroupsOrderBy]: [Order.asc c] and [Order.desc c]
    for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_order_by

let avg_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "avg_bytes"

let avg_edge_request_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "avg_edgeRequestBytes"

let avg_sample_interval : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let date : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "datetime"

let sum_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_bytes"

let sum_cached_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_cachedBytes"

let sum_cached_requests : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_cachedRequests"

let sum_edge_request_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_edgeRequestBytes"

let sum_encrypted_bytes : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_encryptedBytes"

let sum_encrypted_requests : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_encryptedRequests"

let sum_page_views : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_pageViews"

let sum_requests : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_requests"

let sum_threats : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "sum_threats"

let uniq_uniques : [ `ZoneHttpRequests1hGroupsOrderBy ] Order.column =
  Order.column "uniq_uniques"
