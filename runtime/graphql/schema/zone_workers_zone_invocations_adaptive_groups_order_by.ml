(** The enum [ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy]: [Order.asc c]
    and [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_order_by

let avg_avg_cpu_time :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_avgCpuTime"

let avg_sample_interval :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let constant_script_id :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "constantScriptId"

let date : [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_hour :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetime"

let http_response_status :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "httpResponseStatus"

let script_name :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptName"

let stable_id :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "stableId"

let status : [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "status"

let sum_requests :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requests"

let sum_response_body_size :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_responseBodySize"

let sum_subrequests :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_subrequests"

let sum_total_cpu_time :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalCpuTime"
