(** The input object [AccountKvOperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let action_type :
    ( string,
      Filter.text,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "actionType" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let namespace_id :
    ( string,
      Filter.text,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "namespaceId" Jsont.string

let response_status_code :
    ( int,
      Filter.ordered,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "responseStatusCode" Jsont.int

let result :
    ( string,
      Filter.text,
      [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "result" Jsont.string
