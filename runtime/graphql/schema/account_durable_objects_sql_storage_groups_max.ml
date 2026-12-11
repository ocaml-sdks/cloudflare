(** The object type [AccountDurableObjectsSqlStorageGroupsMax]. *)

open Graphql_select

type t = Types.account_durable_objects_sql_storage_groups_max

(** Max of stored bytes *)
let stored_bytes : (int64, t) Selection.t =
  Field.scalar "storedBytes" "uint64" Field.(non_null named) Scalar.int
