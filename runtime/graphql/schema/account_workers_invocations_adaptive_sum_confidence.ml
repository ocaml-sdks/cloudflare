(** The object type [AccountWorkersInvocationsAdaptiveSumConfidence]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let client_disconnects (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "clientDisconnects" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let cpu_time_us (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "cpuTimeUs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let duration (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "duration" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let errors (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "errors" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let full_gc_count (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "fullGcCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let gc_time_us (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "gcTimeUs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let request_duration (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "requestDuration" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_body_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseBodySize" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let startup_cpu_time_us (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "startupCpuTimeUs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let subrequests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "subrequests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let wall_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "wallTime" "Confidence" Field.(non_null named) sel
