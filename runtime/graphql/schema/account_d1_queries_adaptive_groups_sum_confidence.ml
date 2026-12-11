(** The object type [AccountD1QueriesAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let query_duration_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "queryDurationMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_read (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "rowsRead" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_returned (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "rowsReturned" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_written (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "rowsWritten" "Confidence" Field.(non_null named) sel
