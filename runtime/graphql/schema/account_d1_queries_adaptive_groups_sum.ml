(** The object type [AccountD1QueriesAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_sum

(** The total duration queries in D1 took, observed over the queried time
    period. *)
let query_duration_ms : (float, t) Selection.t =
  Field.scalar "queryDurationMs" "float64" Field.(non_null named) Jsont.number

(** The total number of rows scanned, observed over the queried time period. *)
let rows_read : (int64, t) Selection.t =
  Field.scalar "rowsRead" "uint64" Field.(non_null named) Scalar.int

(** The total number of rows returned, observed over the queried time period. *)
let rows_returned : (int64, t) Selection.t =
  Field.scalar "rowsReturned" "uint64" Field.(non_null named) Scalar.int

(** The total number of rows written, observed over the queried time period. *)
let rows_written : (int64, t) Selection.t =
  Field.scalar "rowsWritten" "uint64" Field.(non_null named) Scalar.int
