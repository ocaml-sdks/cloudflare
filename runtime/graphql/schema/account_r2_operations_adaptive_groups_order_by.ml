(** The enum [AccountR2OperationsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_order_by

let action_status : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "actionStatus"

let action_type : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "actionType"

let bucket_name : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "bucketName"

let date : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let eyeball_region : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "eyeballRegion"

let object_name : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "objectName"

let quantiles_response_time_ms_p25 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP25"

let quantiles_response_time_ms_p50 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP50"

let quantiles_response_time_ms_p75 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP75"

let quantiles_response_time_ms_p90 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP90"

let quantiles_response_time_ms_p95 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP95"

let quantiles_response_time_ms_p999 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP999"

let quantiles_response_time_ms_p99 :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseTimeMsP99"

let response_status_code :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseStatusCode"

let storage_class : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "storageClass"

let sum_requests : [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requests"

let sum_response_bytes :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_responseBytes"

let sum_response_object_size :
    [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_responseObjectSize"
