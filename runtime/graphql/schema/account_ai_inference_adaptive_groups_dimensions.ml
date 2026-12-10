(** The object type [AccountAiInferenceAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_dimensions

(** Name for cost metric 1 *)
let cost_metric_name1 : (string, t) Selection.t =
  Field.scalar "costMetricName1" "string" Field.(non_null named) Jsont.string

(** Name for cost metric 2 *)
let cost_metric_name2 : (string, t) Selection.t =
  Field.scalar "costMetricName2" "string" Field.(non_null named) Jsont.string

(** Value for cost metric 1 *)
let cost_metric_value1 : (float, t) Selection.t =
  Field.scalar "costMetricValue1" "float64" Field.(non_null named) Jsont.number

(** Value for cost metric 2 *)
let cost_metric_value2 : (float, t) Selection.t =
  Field.scalar "costMetricValue2" "float64" Field.(non_null named) Jsont.number

(** The date when the inference starts *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date when the inference starts *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The date and time truncated to six hours *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** Error code *)
let error_code : (int64, t) Selection.t =
  Field.scalar "errorCode" "uint32" Field.(non_null named) Scalar.int

(** Inference time ms *)
let inference_time_ms : (int64, t) Selection.t =
  Field.scalar "inferenceTimeMs" "uint64" Field.(non_null named) Scalar.int

(** ModelId that was trigger to inference *)
let model_id : (string, t) Selection.t =
  Field.scalar "modelId" "string" Field.(non_null named) Jsont.string

(** Model that was trigger to inference is Beta *)
let model_is_beta : (int, t) Selection.t =
  Field.scalar "modelIsBeta" "uint8" Field.(non_null named) Jsont.int

(** Monetization unit *)
let neurons : (float, t) Selection.t =
  Field.scalar "neurons" "float64" Field.(non_null named) Jsont.number

(** Request size in bytes *)
let request_bytes_in : (int64, t) Selection.t =
  Field.scalar "requestBytesIn" "uint64" Field.(non_null named) Scalar.int

(** Request size out bytes *)
let request_bytes_out : (int64, t) Selection.t =
  Field.scalar "requestBytesOut" "uint64" Field.(non_null named) Scalar.int

(** Source who triggered (worker binding, pages binding, rest api) *)
let request_source : (string, t) Selection.t =
  Field.scalar "requestSource" "string" Field.(non_null named) Jsont.string

(** Individual elements from the tags string *)
let tag : (string, t) Selection.t =
  Field.scalar "tag" "string" Field.(non_null named) Jsont.string
