(** The enum [AccountQueueMessageOperationsAdaptiveGroupsOrderBy]: [Order.asc c]
    and [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups_order_by

let action_type :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "actionType"

let avg_lag_time :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_lagTime"

let avg_retry_count :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_retryCount"

let avg_sample_interval :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let consumer_type :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "consumerType"

let count : [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "count"

let date : [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_message_size :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_messageSize"

let outcome :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "outcome"

let queue_id :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "queueId"

let sum_billable_operations :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_billableOperations"

let sum_bytes :
    [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_bytes"
