(** The input object
    [AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_browser_rendering_api_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let browser_session_end_time :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "browserSessionEndTime" Scalar.date_time

let browser_session_start_time :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "browserSessionStartTime" Scalar.date_time

let crawl_job_id :
    ( string,
      Filter.text,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "crawlJobId" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let endpoint :
    ( string,
      Filter.text,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "endpoint" Jsont.string

let request_end_time :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestEndTime" Scalar.date_time

let request_end_timestamp :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestEndTimestamp" Scalar.date_time

let request_id :
    ( string,
      Filter.text,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestId" Jsont.string

let request_start_time :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestStartTime" Scalar.date_time

let request_start_timestamp :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestStartTimestamp" Scalar.date_time

let session_id :
    ( string,
      Filter.text,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sessionId" Jsont.string

let status :
    ( int64,
      Filter.ordered,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Scalar.int

let target_url :
    ( string,
      Filter.text,
      [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "targetUrl" Jsont.string
