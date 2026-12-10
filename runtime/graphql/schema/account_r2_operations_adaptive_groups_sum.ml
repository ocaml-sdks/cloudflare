(** The object type [AccountR2OperationsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_sum

(** Sum of Requests *)
let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

(** Sum of retrieved bytes *)
let response_bytes : (int64, t) Selection.t =
  Field.scalar "responseBytes" "uint64" Field.(non_null named) Scalar.int

(** Sum of Response Object Sizes *)
let response_object_size : (int64, t) Selection.t =
  Field.scalar "responseObjectSize" "uint64" Field.(non_null named) Scalar.int
