(** The object type [ZoneHttpRequests1dGroupsAvg]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_avg

let bytes : (float, t) Selection.t =
  Field.scalar "bytes" "float64" Field.(non_null named) Jsont.number

let edge_request_bytes : (float, t) Selection.t =
  Field.scalar "edgeRequestBytes" "float64" Field.(non_null named) Jsont.number

(** Average sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
