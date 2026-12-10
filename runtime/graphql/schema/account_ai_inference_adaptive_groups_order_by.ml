(** The enum [AccountAiInferenceAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_order_by

let cost_metric_name1 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "costMetricName1"

let cost_metric_name2 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "costMetricName2"

let cost_metric_value1 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "costMetricValue1"

let cost_metric_value2 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "costMetricValue2"

let count : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let error_code : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "errorCode"

let inference_time_ms :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "inferenceTimeMs"

let model_id : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "modelId"

let model_is_beta : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "modelIsBeta"

let neurons : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "neurons"

let request_bytes_in : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "requestBytesIn"

let request_bytes_out :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestBytesOut"

let request_source : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestSource"

let sum_total_audio_seconds :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalAudioSeconds"

let sum_total_cost_metric_value1 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalCostMetricValue1"

let sum_total_cost_metric_value2 :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalCostMetricValue2"

let sum_total_inference_steps :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalInferenceSteps"

let sum_total_inference_time_ms :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalInferenceTimeMs"

let sum_total_input_length :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalInputLength"

let sum_total_input_tokens :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalInputTokens"

let sum_total_neurons :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalNeurons"

let sum_total_output_tokens :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalOutputTokens"

let sum_total_processed_pixels :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalProcessedPixels"

let sum_total_processed_tiles :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalProcessedTiles"

let sum_total_request_bytes_in :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalRequestBytesIn"

let sum_total_request_bytes_out :
    [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_totalRequestBytesOut"

let sum_total_tiles : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_totalTiles"

let tag : [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Order.column =
  Order.column "tag"
