(** The enum [AccountQueueConsumerMetricsAdaptiveGroupsOrderBy]: [Order.asc c]
    and [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_queue_consumer_metrics_adaptive_groups_order_by

let avg_concurrency :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_concurrency"

let avg_sample_interval :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let date : [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let queue_id :
    [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "queueId"
