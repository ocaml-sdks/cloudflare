(** The object type [AccountWorkflowsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_sum

(** Total operations across all step types per dimension *)
let all_step_count : (int64, t) Selection.t =
  Field.scalar "allStepCount" "uint32" Field.(non_null named) Scalar.int

(** CPU time per dimension (ms) *)
let cpu_time : (int64, t) Selection.t =
  Field.scalar "cpuTime" "uint32" Field.(non_null named) Scalar.int

(** Execution duration per dimension (GB*s) *)
let execution_duration : (int64, t) Selection.t =
  Field.scalar "executionDuration" "uint32" Field.(non_null named) Scalar.int

(** Number of retries per dimension *)
let retry_count : (int64, t) Selection.t =
  Field.scalar "retryCount" "uint32" Field.(non_null named) Scalar.int

(** Total step.do operations per dimension *)
let step_count : (int64, t) Selection.t =
  Field.scalar "stepCount" "uint32" Field.(non_null named) Scalar.int

(** Total instance storage growth rate per dimension *)
let storage_rate : (int64, t) Selection.t =
  Field.scalar "storageRate" "uint64" Field.(non_null named) Scalar.int

(** Total wall time per dimension *)
let wall_time : (int64, t) Selection.t =
  Field.scalar "wallTime" "uint64" Field.(non_null named) Scalar.int
