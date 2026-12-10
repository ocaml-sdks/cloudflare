(** The enum [AccountKvOperationsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_order_by

let action_type : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "actionType"

let avg_sample_interval :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let client_type : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientType"

let count : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_latency_ms : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "max_latencyMs"

let max_object_bytes :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_objectBytes"

let min_latency_ms : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "min_latencyMs"

let min_object_bytes :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "min_objectBytes"

let namespace_deleted :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "namespaceDeleted"

let namespace_id : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "namespaceId"

let quantiles_latency_ms_p25 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP25"

let quantiles_latency_ms_p50 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP50"

let quantiles_latency_ms_p75 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP75"

let quantiles_latency_ms_p90 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP90"

let quantiles_latency_ms_p95 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP95"

let quantiles_latency_ms_p999 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP999"

let quantiles_latency_ms_p99 :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_latencyMsP99"

let response_status_code :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseStatusCode"

let result : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "result"

let sum_object_bytes :
    [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_objectBytes"

let sum_requests : [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requests"
