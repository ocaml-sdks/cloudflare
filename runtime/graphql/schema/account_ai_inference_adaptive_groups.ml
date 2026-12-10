(** The object type [AccountAiInferenceAdaptiveGroups].

    Aggregated AI Inference logs with adaptive sampling *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.account_ai_inference_adaptive_groups_confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "confidence" "AccountAiInferenceAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Total number of inferences for an account *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_ai_inference_adaptive_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountAiInferenceAdaptiveGroupsDimensions"
    Field.named sel

let sum (sel : ('a, Types.account_ai_inference_adaptive_groups_sum) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "AccountAiInferenceAdaptiveGroupsSum" Field.named sel
