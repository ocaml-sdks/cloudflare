(** The object type [ZoneWorkersZoneInvocationsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_avg

(** Average CPU time used per request (in microseconds) *)
let avg_cpu_time : (int64, t) Selection.t =
  Field.scalar "avgCpuTime" "uint64" Field.(non_null named) Scalar.int

(** Average sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
