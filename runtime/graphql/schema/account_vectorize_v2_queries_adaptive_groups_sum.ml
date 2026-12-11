(** The object type [AccountVectorizeV2QueriesAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_sum

(** The number of queried vector dimensions in Vectorize over the queried time
    period. This metric must always be fetched along with the 'indexName' and
    'datetime' dimensions, as well as a 'requestStatus:2xx' filter to estimate
    billable usage. *)
let queried_vector_dimensions : (int64, t) Selection.t =
  Field.scalar "queriedVectorDimensions" "uint64"
    Field.(non_null named)
    Scalar.int

(** Total latency (in milliseconds) of serving Vectorize queries over the
    queried time period *)
let request_duration_ms : (int64, t) Selection.t =
  Field.scalar "requestDurationMs" "uint64" Field.(non_null named) Scalar.int

(** The number of vectors served in Vectorize queries over the queried time
    period. *)
let served_vector_count : (int64, t) Selection.t =
  Field.scalar "servedVectorCount" "uint64" Field.(non_null named) Scalar.int
