(** The object type [AccountD1AnalyticsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_quantiles

(** The total number of bytes in the response, including all returned rows and
    metadata (25th percentile). *)
let query_batch_response_bytes_p25 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP25" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (50th percentile). *)
let query_batch_response_bytes_p50 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP50" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (75th percentile). *)
let query_batch_response_bytes_p75 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP75" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (90th percentile). *)
let query_batch_response_bytes_p90 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP90" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (95th percentile). *)
let query_batch_response_bytes_p95 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP95" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (99th percentile). *)
let query_batch_response_bytes_p99 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP99" "float64"
    Field.(non_null named)
    Jsont.number

(** The total number of bytes in the response, including all returned rows and
    metadata (99.9th percentile). *)
let query_batch_response_bytes_p999 : (float, t) Selection.t =
  Field.scalar "queryBatchResponseBytesP999" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (25th percentile). *)
let query_batch_time_ms_p25 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (50th percentile). *)
let query_batch_time_ms_p50 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (75th percentile). *)
let query_batch_time_ms_p75 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (90th percentile). *)
let query_batch_time_ms_p90 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (95th percentile). *)
let query_batch_time_ms_p95 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (99th percentile). *)
let query_batch_time_ms_p99 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** Query batch response time in milliseconds (99.9th percentile). *)
let query_batch_time_ms_p999 : (float, t) Selection.t =
  Field.scalar "queryBatchTimeMsP999" "float64"
    Field.(non_null named)
    Jsont.number
