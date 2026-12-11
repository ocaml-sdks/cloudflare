(** The object type [AccountVectorizeV2QueriesAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_quantiles

(** 25th percentile latency (milliseconds) *)
let request_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP25" "float32"
    Field.(non_null named)
    Jsont.number

(** 50th percentile latency (milliseconds) *)
let request_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP50" "float32"
    Field.(non_null named)
    Jsont.number

(** 75th percentile latency (milliseconds) *)
let request_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP75" "float32"
    Field.(non_null named)
    Jsont.number

(** 90th percentile latency (milliseconds) *)
let request_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP90" "float32"
    Field.(non_null named)
    Jsont.number

(** 95th percentile latency (milliseconds) *)
let request_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP95" "float32"
    Field.(non_null named)
    Jsont.number

(** 99th percentile latency (milliseconds) *)
let request_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP99" "float32"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile latency (milliseconds) *)
let request_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "requestDurationMsP999" "float32"
    Field.(non_null named)
    Jsont.number
