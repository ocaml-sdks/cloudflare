(** The object type [ZoneWorkersZoneInvocationsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_body_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseBodySize" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let subrequests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "subrequests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_cpu_time (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalCpuTime" "Confidence" Field.(non_null named) sel
