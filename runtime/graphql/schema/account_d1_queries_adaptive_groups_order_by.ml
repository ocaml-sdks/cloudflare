(** The enum [AccountD1QueriesAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_order_by

let avg_query_duration_ms :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_queryDurationMs"

let avg_rows_read : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_rowsRead"

let avg_rows_returned : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "avg_rowsReturned"

let avg_rows_written : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_rowsWritten"

let avg_sample_interval :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let count : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let database_id : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "databaseId"

let database_role : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "databaseRole"

let date : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeSixHours"

let datetime : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let error : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "error"

let quantiles_query_duration_ms_p25 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP25"

let quantiles_query_duration_ms_p50 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP50"

let quantiles_query_duration_ms_p75 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP75"

let quantiles_query_duration_ms_p90 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP90"

let quantiles_query_duration_ms_p95 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP95"

let quantiles_query_duration_ms_p999 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP999"

let quantiles_query_duration_ms_p99 :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_queryDurationMsP99"

let query : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "query"

let served_by_instance : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "servedByInstance"

let served_by_region : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "servedByRegion"

let sum_query_duration_ms :
    [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_queryDurationMs"

let sum_rows_read : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rowsRead"

let sum_rows_returned : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_rowsReturned"

let sum_rows_written : [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rowsWritten"
