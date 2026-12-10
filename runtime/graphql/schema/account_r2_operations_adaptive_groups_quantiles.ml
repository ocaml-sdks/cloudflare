(** The object type [AccountR2OperationsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_quantiles

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (25th percentile) *)
let response_time_ms_p25 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP25" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (50th percentile) *)
let response_time_ms_p50 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP50" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (75th percentile) *)
let response_time_ms_p75 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP75" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (90th percentile) *)
let response_time_ms_p90 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP90" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (95th percentile) *)
let response_time_ms_p95 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP95" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (99th percentile) *)
let response_time_ms_p99 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP99" "int64" Field.(non_null named) Scalar.int

(** Time in milliseconds from when R2 started handling the request until it
    began sending response headers, weighted by the adaptive sample interval; -1
    when no request in the group has a valid measurement (99.9th percentile) *)
let response_time_ms_p999 : (int64, t) Selection.t =
  Field.scalar "responseTimeMsP999" "int64" Field.(non_null named) Scalar.int
