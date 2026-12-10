(** The enum [AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy]:
    [Order.asc c] and [Order.desc c] for each column [c], from the library's
    [Order]. *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_order_by

let avg_sample_interval :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let colo_code :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "coloCode"

let constant_script_id :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "constantScriptId"

let date :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let environment_name :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "environmentName"

let is_preview :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isPreview"

let max_datetime :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_datetime"

let max_response_body_size :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_responseBodySize"

let max_wall_time :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_wallTime"

let min_response_body_size :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "min_responseBodySize"

let min_wall_time :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "min_wallTime"

let name :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "name"

let namespace_id :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "namespaceId"

let object_id :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "objectId"

let preview_constant_script_id :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "previewConstantScriptId"

let preview_slug :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "previewSlug"

let quantiles_cpu_time_p25 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP25"

let quantiles_cpu_time_p50 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP50"

let quantiles_cpu_time_p75 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP75"

let quantiles_cpu_time_p90 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP90"

let quantiles_cpu_time_p95 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP95"

let quantiles_cpu_time_p999 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP999"

let quantiles_cpu_time_p99 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP99"

let quantiles_response_body_size_p25 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP25"

let quantiles_response_body_size_p50 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP50"

let quantiles_response_body_size_p75 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP75"

let quantiles_response_body_size_p90 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP90"

let quantiles_response_body_size_p95 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP95"

let quantiles_response_body_size_p999 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP999"

let quantiles_response_body_size_p99 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP99"

let quantiles_wall_time_p25 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP25"

let quantiles_wall_time_p50 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP50"

let quantiles_wall_time_p75 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP75"

let quantiles_wall_time_p90 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP90"

let quantiles_wall_time_p95 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP95"

let quantiles_wall_time_p999 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP999"

let quantiles_wall_time_p99 :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP99"

let script_name :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptName"

let script_version :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "scriptVersion"

let stable_id :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "stableId"

let status :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "status"

let sum_errors :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_errors"

let sum_requests :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requests"

let sum_response_body_size :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_responseBodySize"

let sum_wall_time :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wallTime"

let type_ :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "type"
