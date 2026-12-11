(** The input object
    [AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t =
  Types.account_workers_analytics_engine_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let dataset :
    ( string,
      Filter.text,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "dataset" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time
