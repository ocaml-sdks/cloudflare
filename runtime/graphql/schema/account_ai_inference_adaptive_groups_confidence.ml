(** The object type [AccountAiInferenceAdaptiveGroupsConfidence]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_confidence

(** Total number of inferences for an account, with confidence intervals *)
let count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "count" "Confidence" Field.(non_null named) sel

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number

let sum
    (sel :
      ( 'a,
        Types.account_ai_inference_adaptive_groups_sum_confidence )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "sum" "AccountAiInferenceAdaptiveGroupsSumConfidence" Field.named
    sel
