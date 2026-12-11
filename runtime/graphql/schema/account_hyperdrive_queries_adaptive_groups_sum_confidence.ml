(** The object type [AccountHyperdriveQueriesAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let client_write_latency (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "clientWriteLatency" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let connection_latency (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "connectionLatency" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let origin_read_latency (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "originReadLatency" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let origin_write_latency (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "originWriteLatency" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let query_bytes (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "queryBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let query_latency (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "queryLatency" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let result_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "resultBytes" "Confidence" Field.(non_null named) sel
