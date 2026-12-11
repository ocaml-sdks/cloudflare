(** The object type [AccountVectorizeV2QueriesAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_avg

(** Average latency (in milliseconds) of serving a Vectorize query *)
let request_duration_ms : (int64, t) Selection.t =
  Field.scalar "requestDurationMs" "uint64" Field.(non_null named) Scalar.int
