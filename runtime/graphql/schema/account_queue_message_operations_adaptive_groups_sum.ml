(** The object type [AccountQueueMessageOperationsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups_sum

(** Number of Billable Operations (some message operations count as multiple
    billable operations) *)
let billable_operations : (int64, t) Selection.t =
  Field.scalar "billableOperations" "uint64" Field.(non_null named) Scalar.int

(** Total size (in bytes) of message operations *)
let bytes : (int64, t) Selection.t =
  Field.scalar "bytes" "uint64" Field.(non_null named) Scalar.int
