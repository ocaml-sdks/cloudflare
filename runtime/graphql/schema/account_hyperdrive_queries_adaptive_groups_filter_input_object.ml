(** The input object [AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject].
*)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let cache_status :
    ( string,
      Filter.text,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "cacheStatus" Jsont.string

let colo_code :
    ( string,
      Filter.text,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let config_id :
    ( string,
      Filter.text,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "configId" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let event_status :
    ( string,
      Filter.text,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "eventStatus" Jsont.string

let is_free :
    ( string,
      Filter.text,
      [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "isFree" Jsont.string
