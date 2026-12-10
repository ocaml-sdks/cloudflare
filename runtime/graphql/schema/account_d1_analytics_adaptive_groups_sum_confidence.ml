(** The object type [AccountD1AnalyticsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let query_batch_response_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "queryBatchResponseBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let read_queries (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "readQueries" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_read (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "rowsRead" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_written (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "rowsWritten" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let write_queries (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "writeQueries" "Confidence" Field.(non_null named) sel
