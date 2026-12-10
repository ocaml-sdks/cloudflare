(** The object type [AccountD1AnalyticsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_sum

(** The total number of bytes in the response, including all returned rows and
    metadata. *)
let query_batch_response_bytes : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytes" "float64"
    Field.(non_null named)
    Jsont.number

(** The number of read queries. *)
let read_queries : (int64, t) Selection.t =
  Field.scalar "readQueries" "uint64" Field.(non_null named) Scalar.int

(** The number of rows your queries read. *)
let rows_read : (int64, t) Selection.t =
  Field.scalar "rowsRead" "uint64" Field.(non_null named) Scalar.int

(** The number of rows your queries wrote. *)
let rows_written : (int64, t) Selection.t =
  Field.scalar "rowsWritten" "uint64" Field.(non_null named) Scalar.int

(** The number of write queries. *)
let write_queries : (int64, t) Selection.t =
  Field.scalar "writeQueries" "uint64" Field.(non_null named) Scalar.int
