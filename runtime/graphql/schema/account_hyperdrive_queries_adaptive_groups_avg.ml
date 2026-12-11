(** The object type [AccountHyperdriveQueriesAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_avg

(** Average latency (in milliseconds) of retrieving a connection to the origin
    database *)
let connection_latency : (int64, t) Selection.t =
  Field.scalar "connectionLatency" "uint64" Field.(non_null named) Scalar.int

(** Average size (in bytes) of queries handled by Hyperdrive *)
let query_bytes : (int64, t) Selection.t =
  Field.scalar "queryBytes" "uint64" Field.(non_null named) Scalar.int

(** Average latency (in milliseconds) of serving a query using Hyperdrive *)
let query_latency : (int64, t) Selection.t =
  Field.scalar "queryLatency" "uint64" Field.(non_null named) Scalar.int

(** Average size (in bytes) of query results served by Hyperdrive *)
let result_bytes : (int64, t) Selection.t =
  Field.scalar "resultBytes" "uint64" Field.(non_null named) Scalar.int

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
