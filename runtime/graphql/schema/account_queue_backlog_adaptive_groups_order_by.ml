(** The enum [AccountQueueBacklogAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_queue_backlog_adaptive_groups_order_by

let avg_bytes : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_bytes"

let avg_messages : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_messages"

let avg_sample_interval :
    [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let date : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let queue_id : [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Order.column =
  Order.column "queueId"
