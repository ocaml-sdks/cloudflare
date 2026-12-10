(** The object type [AccountR2StorageAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_r2_storage_adaptive_groups_max

(** Max of metadata size *)
let metadata_size : (int64, t) Selection.t =
  Field.scalar "metadataSize" "uint64" Field.(non_null named) Scalar.int

(** Max of object count *)
let object_count : (int64, t) Selection.t =
  Field.scalar "objectCount" "uint64" Field.(non_null named) Scalar.int

(** Max of payload size *)
let payload_size : (int64, t) Selection.t =
  Field.scalar "payloadSize" "uint64" Field.(non_null named) Scalar.int

(** Max of upload count *)
let upload_count : (int64, t) Selection.t =
  Field.scalar "uploadCount" "uint64" Field.(non_null named) Scalar.int
