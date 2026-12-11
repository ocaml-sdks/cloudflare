(** The enum [AccountDurableObjectsPeriodicGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_order_by

let actor_memory_mb :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "actorMemoryMb"

let avg_sample_interval :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let colo_code : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "coloCode"

let count : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column
    =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_active_websocket_connections :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "max_activeWebsocketConnections"

let max_memory_usage_bytes :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "max_memoryUsageBytes"

let name : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "name"

let namespace_id : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column
    =
  Order.column "namespaceId"

let object_id : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "objectId"

let quantiles_memory_usage_bytes_p25 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP25"

let quantiles_memory_usage_bytes_p50 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP50"

let quantiles_memory_usage_bytes_p75 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP75"

let quantiles_memory_usage_bytes_p90 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP90"

let quantiles_memory_usage_bytes_p95 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP95"

let quantiles_memory_usage_bytes_p999 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP999"

let quantiles_memory_usage_bytes_p99 :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP99"

let sum_active_time :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_activeTime"

let sum_cpu_time : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column
    =
  Order.column "sum_cpuTime"

let sum_duration : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column
    =
  Order.column "sum_duration"

let sum_exceeded_cpu_errors :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_exceededCpuErrors"

let sum_exceeded_memory_errors :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_exceededMemoryErrors"

let sum_fatal_internal_errors :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_fatalInternalErrors"

let sum_inbound_websocket_msg_count :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_inboundWebsocketMsgCount"

let sum_outbound_websocket_msg_count :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_outboundWebsocketMsgCount"

let sum_rows_read : [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column
    =
  Order.column "sum_rowsRead"

let sum_rows_written :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_rowsWritten"

let sum_storage_deletes :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_storageDeletes"

let sum_storage_read_units :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_storageReadUnits"

let sum_storage_write_units :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_storageWriteUnits"

let sum_subrequests :
    [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Order.column =
  Order.column "sum_subrequests"
