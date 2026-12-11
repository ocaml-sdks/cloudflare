(** The object type [AccountDurableObjectsPeriodicGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_quantiles

(** Isolate memory usage 25th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p25 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 50th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p50 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 75th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p75 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 90th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p90 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 95th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p95 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 99th percentile across Durable Object periodic metrics
    \- bytes *)
let memory_usage_bytes_p99 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate memory usage 99.9th percentile across Durable Object periodic
    metrics - bytes *)
let memory_usage_bytes_p999 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP999" "float32"
    Field.(non_null named)
    Jsont.number
