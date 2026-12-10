(** The object type [AccountD1AnalyticsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_avg

(** The total number of bytes in the response, including all returned rows and
    metadata (average/mean). *)
let query_batch_response_bytes : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytes" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (average/mean). *)
let query_batch_time_ms : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMs" "float64" Field.(non_null named) Jsont.number

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
