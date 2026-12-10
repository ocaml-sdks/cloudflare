(** The object type [AccountQueueMessageOperationsAdaptiveGroupsSumConfidence].
*)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let billable_operations (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "billableOperations" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let bytes (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "bytes" "Confidence" Field.(non_null named) sel
