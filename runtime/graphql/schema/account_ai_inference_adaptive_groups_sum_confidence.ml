(** The object type [AccountAiInferenceAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let total_audio_seconds (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalAudioSeconds" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_cost_metric_value1 (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalCostMetricValue1" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_cost_metric_value2 (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalCostMetricValue2" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_inference_steps (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalInferenceSteps" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_inference_time_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalInferenceTimeMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_input_length (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalInputLength" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_input_tokens (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalInputTokens" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_neurons (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalNeurons" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_output_tokens (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalOutputTokens" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_processed_pixels (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalProcessedPixels" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_processed_tiles (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalProcessedTiles" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_request_bytes_in (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalRequestBytesIn" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_request_bytes_out (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "totalRequestBytesOut" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let total_tiles (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "totalTiles" "Confidence" Field.(non_null named) sel
