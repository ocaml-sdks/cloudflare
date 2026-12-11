(** The object type [AccountVectorizeV2QueriesAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let request_duration_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "requestDurationMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let served_vector_count (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "servedVectorCount" "Confidence" Field.(non_null named) sel
