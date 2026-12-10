(** The object type [AccountKvOperationsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_sum

(** Total bytes of all objects *)
let object_bytes : (int64, t) Selection.t =
  Field.scalar "objectBytes" "uint64" Field.(non_null named) Scalar.int

(** Total number of requests *)
let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
