(** The input object [AccountD1QueriesAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] Filter.condition list ->
    t =
  Filter.make

let database_id :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "databaseId" Jsont.string

let database_role :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "databaseRole" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let error :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "error" Jsont.string

let query :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "query" Jsont.string

let served_by_instance :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "servedByInstance" Jsont.string

let served_by_region :
    ( string,
      Filter.text,
      [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "servedByRegion" Jsont.string
