(** The object type [AccountWorkflowsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let all_step_count (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "allStepCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let cpu_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "cpuTime" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let execution_duration (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "executionDuration" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let retry_count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "retryCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let step_count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "stepCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let storage_rate (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "storageRate" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let wall_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "wallTime" "Confidence" Field.(non_null named) sel
