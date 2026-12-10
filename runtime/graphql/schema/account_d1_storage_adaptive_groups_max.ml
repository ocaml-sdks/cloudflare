(** The object type [AccountD1StorageAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_d1_storage_adaptive_groups_max

(** The maximum size of the database (measured in bytes) observed over the
    queried time period. *)
let database_size_bytes : (int64, t) Selection.t =
  Field.scalar "databaseSizeBytes" "uint64" Field.(non_null named) Scalar.int
