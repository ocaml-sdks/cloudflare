(** The object type [AccountKvOperationsAdaptiveGroupsMin]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_min

(** Min latency *)
let latency_ms : (int64, t) Selection.t =
  Field.scalar "latencyMs" "uint32" Field.(non_null named) Scalar.int

(** Min object bytes *)
let object_bytes : (int64, t) Selection.t =
  Field.scalar "objectBytes" "uint32" Field.(non_null named) Scalar.int
