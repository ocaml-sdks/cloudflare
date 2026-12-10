(** The input object
    [AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let cache_status :
    ( int64,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "cacheStatus" Scalar.int

let colo_code :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let environment_name :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "environmentName" Jsont.string

let hostname :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "hostname" Jsont.string

let http_response_status :
    ( int64,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "httpResponseStatus" Scalar.int

let is_preview :
    ( int,
      Filter.ordered,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isPreview" Jsont.int

let preview_slug :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "previewSlug" Jsont.string

let request_outcome :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestOutcome" Jsont.string

let script_name :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptName" Jsont.string

let script_version :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptVersion" Jsont.string

let usage_model :
    ( string,
      Filter.text,
      [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "usageModel" Jsont.string
