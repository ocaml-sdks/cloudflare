(** The enum [AccountD1AnalyticsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_order_by

let avg_query_batch_response_bytes :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_queryBatchResponseBytes"

let avg_query_batch_time_ms :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_queryBatchTimeMs"

let avg_sample_interval :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let count : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let database_id : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "databaseId"

let database_role : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "databaseRole"

let date : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let quantiles_query_batch_response_bytes_p25 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP25"

let quantiles_query_batch_response_bytes_p50 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP50"

let quantiles_query_batch_response_bytes_p75 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP75"

let quantiles_query_batch_response_bytes_p90 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP90"

let quantiles_query_batch_response_bytes_p95 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP95"

let quantiles_query_batch_response_bytes_p999 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP999"

let quantiles_query_batch_response_bytes_p99 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchResponseBytesP99"

let quantiles_query_batch_time_ms_p25 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP25"

let quantiles_query_batch_time_ms_p50 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP50"

let quantiles_query_batch_time_ms_p75 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP75"

let quantiles_query_batch_time_ms_p90 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP90"

let quantiles_query_batch_time_ms_p95 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP95"

let quantiles_query_batch_time_ms_p999 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP999"

let quantiles_query_batch_time_ms_p99 :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryBatchTimeMsP99"

let served_by_instance :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "servedByInstance"

let served_by_region : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "servedByRegion"

let sum_query_batch_response_bytes :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_queryBatchResponseBytes"

let sum_read_queries : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_readQueries"

let sum_rows_read : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rowsRead"

let sum_rows_written : [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_rowsWritten"

let sum_write_queries :
    [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_writeQueries"
