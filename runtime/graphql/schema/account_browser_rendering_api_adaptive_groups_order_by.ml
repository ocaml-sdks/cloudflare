(** The enum [AccountBrowserRenderingApiAdaptiveGroupsOrderBy]: [Order.asc c]
    and [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_browser_rendering_api_adaptive_groups_order_by

let browser_session_end_time :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "browserSessionEndTime"

let browser_session_start_time :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "browserSessionStartTime"

let count : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let crawl_job_id :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "crawlJobId"

let date : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetime"

let endpoint : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "endpoint"

let env : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "env"

let request_end_time :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestEndTime"

let request_end_timestamp :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestEndTimestamp"

let request_id :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestId"

let request_start_time :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestStartTime"

let request_start_timestamp :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestStartTimestamp"

let session_id :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sessionId"

let status : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "status"

let target_url :
    [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "targetUrl"

let tier : [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Order.column =
  Order.column "tier"
