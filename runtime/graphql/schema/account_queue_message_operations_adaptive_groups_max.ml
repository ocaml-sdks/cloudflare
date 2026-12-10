(** The object type [AccountQueueMessageOperationsAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups_max

(** Max Message Size *)
let message_size : (int64, t) Selection.t =
  Field.scalar "messageSize" "uint32" Field.(non_null named) Scalar.int
