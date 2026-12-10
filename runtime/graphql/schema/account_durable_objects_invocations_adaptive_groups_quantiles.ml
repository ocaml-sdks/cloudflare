(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsQuantiles].
*)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_quantiles

(** CPU time 25th percentile - microseconds *)
let cpu_time_p25 : (float, t) Selection.t =
  Field.scalar "cpuTimeP25" "float32" Field.(non_null named) Jsont.number

(** CPU time 50th percentile - microseconds *)
let cpu_time_p50 : (float, t) Selection.t =
  Field.scalar "cpuTimeP50" "float32" Field.(non_null named) Jsont.number

(** CPU time 75th percentile - microseconds *)
let cpu_time_p75 : (float, t) Selection.t =
  Field.scalar "cpuTimeP75" "float32" Field.(non_null named) Jsont.number

(** CPU time 90th percentile - microseconds *)
let cpu_time_p90 : (float, t) Selection.t =
  Field.scalar "cpuTimeP90" "float32" Field.(non_null named) Jsont.number

(** CPU time 95th percentile - microseconds *)
let cpu_time_p95 : (float, t) Selection.t =
  Field.scalar "cpuTimeP95" "float32" Field.(non_null named) Jsont.number

(** CPU time 99th percentile - microseconds *)
let cpu_time_p99 : (float, t) Selection.t =
  Field.scalar "cpuTimeP99" "float32" Field.(non_null named) Jsont.number

(** CPU time 99.9th percentile - microseconds *)
let cpu_time_p999 : (float, t) Selection.t =
  Field.scalar "cpuTimeP999" "float32" Field.(non_null named) Jsont.number

(** Response body size 25th percentile - bytes *)
let response_body_size_p25 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 50th percentile - bytes *)
let response_body_size_p50 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 75th percentile - bytes *)
let response_body_size_p75 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 90th percentile - bytes *)
let response_body_size_p90 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 95th percentile - bytes *)
let response_body_size_p95 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 99th percentile - bytes *)
let response_body_size_p99 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 99.9th percentile - bytes *)
let response_body_size_p999 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Wall time 25th percentile - microseconds *)
let wall_time_p25 : (float, t) Selection.t =
  Field.scalar "wallTimeP25" "float32" Field.(non_null named) Jsont.number

(** Wall time 50th percentile - microseconds *)
let wall_time_p50 : (float, t) Selection.t =
  Field.scalar "wallTimeP50" "float32" Field.(non_null named) Jsont.number

(** Wall time 75th percentile - microseconds *)
let wall_time_p75 : (float, t) Selection.t =
  Field.scalar "wallTimeP75" "float32" Field.(non_null named) Jsont.number

(** Wall time 90th percentile - microseconds *)
let wall_time_p90 : (float, t) Selection.t =
  Field.scalar "wallTimeP90" "float32" Field.(non_null named) Jsont.number

(** Wall time 95th percentile - microseconds *)
let wall_time_p95 : (float, t) Selection.t =
  Field.scalar "wallTimeP95" "float32" Field.(non_null named) Jsont.number

(** Wall time 99th percentile - microseconds *)
let wall_time_p99 : (float, t) Selection.t =
  Field.scalar "wallTimeP99" "float32" Field.(non_null named) Jsont.number

(** Wall time 99.9th percentile - microseconds *)
let wall_time_p999 : (float, t) Selection.t =
  Field.scalar "wallTimeP999" "float32" Field.(non_null named) Jsont.number
