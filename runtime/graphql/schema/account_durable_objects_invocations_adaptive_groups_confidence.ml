(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsConfidence].
*)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_confidence

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number

(** The sum of values for a metric per dimension, with confidence intervals *)
let sum
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_sum_confidence
      )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "sum" "AccountDurableObjectsInvocationsAdaptiveGroupsSumConfidence"
    Field.named sel
