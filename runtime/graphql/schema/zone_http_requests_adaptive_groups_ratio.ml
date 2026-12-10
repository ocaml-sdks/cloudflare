(** The object type [ZoneHttpRequestsAdaptiveGroupsRatio]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_ratio

let status4xx : (float, t) Selection.t =
  Field.scalar "status4xx" "float64" Field.(non_null named) Jsont.number

let status5xx : (float, t) Selection.t =
  Field.scalar "status5xx" "float64" Field.(non_null named) Jsont.number
