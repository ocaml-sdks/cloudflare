(** The object type [ZoneWorkersZoneInvocationsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_sum

(** Sum of Requests *)
let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

(** Bandwidth (in bytes) returned to eyeball *)
let response_body_size : (int64, t) Selection.t =
  Field.scalar "responseBodySize" "uint64" Field.(non_null named) Scalar.int

(** Number of sub-requests issued by the edge worker *)
let subrequests : (int64, t) Selection.t =
  Field.scalar "subrequests" "uint64" Field.(non_null named) Scalar.int

(** Total CPU time used (in microseconds) *)
let total_cpu_time : (int64, t) Selection.t =
  Field.scalar "totalCpuTime" "uint64" Field.(non_null named) Scalar.int
