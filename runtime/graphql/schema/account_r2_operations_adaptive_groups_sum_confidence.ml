(** The object type [AccountR2OperationsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_object_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseObjectSize" "Confidence" Field.(non_null named) sel
