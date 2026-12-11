(** The enum [AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy]: [Order.asc c]
    and [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_workers_analytics_engine_adaptive_groups_order_by

let count : [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "count"

let dataset :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "dataset"

let date : [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"
