(** The object type [AccountKvOperationsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let object_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "objectBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel
