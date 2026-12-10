(** The object type [AccountKvStorageAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_kv_storage_adaptive_groups_max

(** Max number of bytes *)
let byte_count : (int64, t) Selection.t =
  Field.scalar "byteCount" "uint64" Field.(non_null named) Scalar.int

(** Max number of keys *)
let key_count : (int64, t) Selection.t =
  Field.scalar "keyCount" "uint64" Field.(non_null named) Scalar.int
