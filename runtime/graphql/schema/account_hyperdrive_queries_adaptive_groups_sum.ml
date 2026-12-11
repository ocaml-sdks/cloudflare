(** The object type [AccountHyperdriveQueriesAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_sum

(** Total latency (in milliseconds) of sending query results back to client *)
let client_write_latency : (int64, t) Selection.t =
  Field.scalar "clientWriteLatency" "uint64" Field.(non_null named) Scalar.int

(** Total latency (in milliseconds) of retrieving a connection to the origin
    database *)
let connection_latency : (int64, t) Selection.t =
  Field.scalar "connectionLatency" "uint64" Field.(non_null named) Scalar.int

(** Total latency (in milliseconds) of receiving responses from origin to
    Hyperdrive *)
let origin_read_latency : (int64, t) Selection.t =
  Field.scalar "originReadLatency" "uint64" Field.(non_null named) Scalar.int

(** Total latency (in milliseconds) of sending queries to origin from Hyperdrive
*)
let origin_write_latency : (int64, t) Selection.t =
  Field.scalar "originWriteLatency" "uint64" Field.(non_null named) Scalar.int

(** Total size (in bytes) of queries handled by Hyperdrive *)
let query_bytes : (int64, t) Selection.t =
  Field.scalar "queryBytes" "uint64" Field.(non_null named) Scalar.int

(** Total latency (in milliseconds) of serving a query using Hyperdrive *)
let query_latency : (int64, t) Selection.t =
  Field.scalar "queryLatency" "uint64" Field.(non_null named) Scalar.int

(** Total size (in bytes) of query results served by Hyperdrive *)
let result_bytes : (int64, t) Selection.t =
  Field.scalar "resultBytes" "uint64" Field.(non_null named) Scalar.int
