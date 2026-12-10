(** The enum [AccountWorkersSubrequestsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_order_by

let avg_sample_interval :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let cache_status :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "cacheStatus"

let colo_code : [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "coloCode"

let constant_script_id :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "constantScriptId"

let date : [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetime"

let environment_name :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "environmentName"

let hostname : [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "hostname"

let http_response_status :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "httpResponseStatus"

let is_preview :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isPreview"

let preview_constant_script_id :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "previewConstantScriptId"

let preview_slug :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "previewSlug"

let quantiles_time_to_response_drained_us_p25 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP25"

let quantiles_time_to_response_drained_us_p50 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP50"

let quantiles_time_to_response_drained_us_p75 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP75"

let quantiles_time_to_response_drained_us_p90 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP90"

let quantiles_time_to_response_drained_us_p95 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP95"

let quantiles_time_to_response_drained_us_p999 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP999"

let quantiles_time_to_response_drained_us_p99 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseDrainedUsP99"

let quantiles_time_to_response_us_p25 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP25"

let quantiles_time_to_response_us_p50 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP50"

let quantiles_time_to_response_us_p75 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP75"

let quantiles_time_to_response_us_p90 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP90"

let quantiles_time_to_response_us_p95 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP95"

let quantiles_time_to_response_us_p999 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP999"

let quantiles_time_to_response_us_p99 :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_timeToResponseUsP99"

let request_outcome :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestOutcome"

let script_name :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptName"

let script_tag :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptTag"

let script_version :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptVersion"

let stable_id : [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "stableId"

let sum_request_body_size_uncached :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requestBodySizeUncached"

let sum_request_body_size :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requestBodySize"

let sum_response_body_size :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_responseBodySize"

let sum_subrequests :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_subrequests"

let sum_time_to_response_drained_us :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_timeToResponseDrainedUs"

let sum_time_to_response_us :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_timeToResponseUs"

let usage_model :
    [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "usageModel"
