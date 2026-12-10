(** The input object [AccountWorkersInvocationsAdaptiveFilter_InputObject]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let cache_status :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "cacheStatus" Jsont.string

let colo_code :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let dispatch_namespace_name :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "dispatchNamespaceName" Jsont.string

let environment_name :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "environmentName" Jsont.string

let event_type :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "eventType" Jsont.string

let http_response_status :
    ( int,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "httpResponseStatus" Jsont.int

let is_dispatcher :
    ( int,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isDispatcher" Jsont.int

let is_preview :
    ( int,
      Filter.ordered,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isPreview" Jsont.int

let preview_slug :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "previewSlug" Jsont.string

let script_name :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptName" Jsont.string

let script_tag :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptTag" Jsont.string

let script_version :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptVersion" Jsont.string

let status :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Jsont.string

let tags :
    ( string,
      Filter.array,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "tags" Jsont.string

let usage_model :
    ( string,
      Filter.text,
      [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "usageModel" Jsont.string
