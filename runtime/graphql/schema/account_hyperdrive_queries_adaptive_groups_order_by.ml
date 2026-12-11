(** The enum [AccountHyperdriveQueriesAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_order_by

let avg_connection_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_connectionLatency"

let avg_query_bytes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_queryBytes"

let avg_query_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_queryLatency"

let avg_result_bytes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_resultBytes"

let avg_sample_interval :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let cache_status :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "cacheStatus"

let colo_code : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "coloCode"

let config_id : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "configId"

let count : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let event_status :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "eventStatus"

let is_free : [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isFree"

let sum_client_write_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_clientWriteLatency"

let sum_connection_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_connectionLatency"

let sum_origin_read_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originReadLatency"

let sum_origin_write_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originWriteLatency"

let sum_query_bytes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_queryBytes"

let sum_query_latency :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_queryLatency"

let sum_result_bytes :
    [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_resultBytes"
