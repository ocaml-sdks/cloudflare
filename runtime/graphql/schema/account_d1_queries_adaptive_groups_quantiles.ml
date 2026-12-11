(** The object type [AccountD1QueriesAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_quantiles

(** 25th percentile Query Duration (milliseconds) *)
let query_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Query Duration (milliseconds) *)
let query_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Query Duration (milliseconds) *)
let query_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Query Duration (milliseconds) *)
let query_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Query Duration (milliseconds) *)
let query_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Query Duration (milliseconds) *)
let query_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Query Duration (milliseconds) *)
let query_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "queryDurationMsP999" "float64"
    Field.(non_null named)
    Jsont.number
