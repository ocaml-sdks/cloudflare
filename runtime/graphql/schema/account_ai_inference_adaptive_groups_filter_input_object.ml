(** The input object [AccountAiInferenceAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let cost_metric_name1 :
    ( string,
      Filter.text,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "costMetricName1" Jsont.string

let cost_metric_name2 :
    ( string,
      Filter.text,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "costMetricName2" Jsont.string

let cost_metric_value1 :
    ( float,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "costMetricValue1" Jsont.number

let cost_metric_value2 :
    ( float,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "costMetricValue2" Jsont.number

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let error_code :
    ( int64,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "errorCode" Scalar.int

let inference_time_ms :
    ( int64,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "inferenceTimeMs" Scalar.int

let model_id :
    ( string,
      Filter.text,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "modelId" Jsont.string

let model_is_beta :
    ( int,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "modelIsBeta" Jsont.int

let neurons :
    ( float,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "neurons" Jsont.number

let request_bytes_in :
    ( int64,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestBytesIn" Scalar.int

let request_bytes_out :
    ( int64,
      Filter.ordered,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestBytesOut" Scalar.int

let request_source :
    ( string,
      Filter.text,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestSource" Jsont.string

let tag :
    ( string,
      Filter.text,
      [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "tag" Jsont.string
