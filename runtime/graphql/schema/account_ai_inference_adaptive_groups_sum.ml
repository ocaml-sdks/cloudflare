(** The object type [AccountAiInferenceAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_sum

(** Total audio seconds *)
let total_audio_seconds : (float, t) Selection.t =
  Field.scalar "totalAudioSeconds" "float64" Field.(non_null named) Jsont.number

(** Total value for cost metric 1 *)
let total_cost_metric_value1 : (float, t) Selection.t =
  Field.scalar "totalCostMetricValue1" "float64"
    Field.(non_null named)
    Jsont.number

(** Total value for cost metric 2 *)
let total_cost_metric_value2 : (float, t) Selection.t =
  Field.scalar "totalCostMetricValue2" "float64"
    Field.(non_null named)
    Jsont.number

(** Total inference steps *)
let total_inference_steps : (float, t) Selection.t =
  Field.scalar "totalInferenceSteps" "float64"
    Field.(non_null named)
    Jsont.number

(** Total inference time ms *)
let total_inference_time_ms : (int64, t) Selection.t =
  Field.scalar "totalInferenceTimeMs" "uint64" Field.(non_null named) Scalar.int

(** Total input length *)
let total_input_length : (float, t) Selection.t =
  Field.scalar "totalInputLength" "float64" Field.(non_null named) Jsont.number

(** Total input tokens *)
let total_input_tokens : (float, t) Selection.t =
  Field.scalar "totalInputTokens" "float64" Field.(non_null named) Jsont.number

(** Total neurons *)
let total_neurons : (float, t) Selection.t =
  Field.scalar "totalNeurons" "float64" Field.(non_null named) Jsont.number

(** Total output tokens *)
let total_output_tokens : (float, t) Selection.t =
  Field.scalar "totalOutputTokens" "float64" Field.(non_null named) Jsont.number

(** Total processed pixels *)
let total_processed_pixels : (float, t) Selection.t =
  Field.scalar "totalProcessedPixels" "float64"
    Field.(non_null named)
    Jsont.number

(** Total processed tiles *)
let total_processed_tiles : (float, t) Selection.t =
  Field.scalar "totalProcessedTiles" "float64"
    Field.(non_null named)
    Jsont.number

(** Total bytes in per request *)
let total_request_bytes_in : (int64, t) Selection.t =
  Field.scalar "totalRequestBytesIn" "uint64" Field.(non_null named) Scalar.int

(** Total bytes out per request *)
let total_request_bytes_out : (int64, t) Selection.t =
  Field.scalar "totalRequestBytesOut" "uint64" Field.(non_null named) Scalar.int

(** Total tiles *)
let total_tiles : (float, t) Selection.t =
  Field.scalar "totalTiles" "float64" Field.(non_null named) Jsont.number
