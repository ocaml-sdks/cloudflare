(** The object type [AccountWorkflowsAdaptiveGroupsConfidence]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_confidence

(** Number of events(workflow invocations) per dimension, with confidence
    intervals *)
let count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "count" "Confidence" Field.(non_null named) sel

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number

let sum
    (sel :
      ('a, Types.account_workflows_adaptive_groups_sum_confidence) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "AccountWorkflowsAdaptiveGroupsSumConfidence" Field.named sel
