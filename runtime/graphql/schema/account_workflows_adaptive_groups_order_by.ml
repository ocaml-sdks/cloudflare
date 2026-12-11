(** The enum [AccountWorkflowsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_order_by

let avg_cpu_time : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_cpuTime"

let avg_wall_time : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_wallTime"

let count : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let event_type : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "eventType"

let instance_id : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "instanceId"

let sum_all_step_count : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_allStepCount"

let sum_cpu_time : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_cpuTime"

let sum_execution_duration :
    [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_executionDuration"

let sum_retry_count : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_retryCount"

let sum_step_count : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_stepCount"

let sum_storage_rate : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_storageRate"

let sum_wall_time : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wallTime"

let workflow_name : [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "workflowName"
