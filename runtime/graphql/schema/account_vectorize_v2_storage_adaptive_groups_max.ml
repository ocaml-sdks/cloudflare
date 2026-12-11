(** The object type [AccountVectorizeV2StorageAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_vectorize_v2_storage_adaptive_groups_max

(** The maximum number of stored vector dimensions in Vectorize over the queried
    time period. *)
let stored_vector_dimensions : (int64, t) Selection.t =
  Field.scalar "storedVectorDimensions" "uint64"
    Field.(non_null named)
    Scalar.int

(** The maximum number of stored vectors in Vectorize over the queried time
    period. *)
let vector_count : (int64, t) Selection.t =
  Field.scalar "vectorCount" "uint64" Field.(non_null named) Scalar.int
