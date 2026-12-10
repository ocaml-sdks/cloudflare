(** The input object [AccountAiInferenceAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_ai_inference_adaptive_groups_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?cost_metric_name1 ?cost_metric_name1_geq
    ?cost_metric_name1_gt ?cost_metric_name1_ilike ?cost_metric_name1_in
    ?cost_metric_name1_leq ?cost_metric_name1_like ?cost_metric_name1_lt
    ?cost_metric_name1_neq ?cost_metric_name1_notin ?cost_metric_name1_notlike
    ?cost_metric_name2 ?cost_metric_name2_geq ?cost_metric_name2_gt
    ?cost_metric_name2_ilike ?cost_metric_name2_in ?cost_metric_name2_leq
    ?cost_metric_name2_like ?cost_metric_name2_lt ?cost_metric_name2_neq
    ?cost_metric_name2_notin ?cost_metric_name2_notlike ?cost_metric_value1
    ?cost_metric_value1_geq ?cost_metric_value1_gt ?cost_metric_value1_in
    ?cost_metric_value1_leq ?cost_metric_value1_lt ?cost_metric_value1_neq
    ?cost_metric_value1_notin ?cost_metric_value2 ?cost_metric_value2_geq
    ?cost_metric_value2_gt ?cost_metric_value2_in ?cost_metric_value2_leq
    ?cost_metric_value2_lt ?cost_metric_value2_neq ?cost_metric_value2_notin
    ?date ?date_geq ?date_gt ?date_in ?date_leq ?date_lt ?date_neq ?date_notin
    ?datetime ?datetime_fifteen_minutes ?datetime_fifteen_minutes_geq
    ?datetime_fifteen_minutes_gt ?datetime_fifteen_minutes_in
    ?datetime_fifteen_minutes_leq ?datetime_fifteen_minutes_lt
    ?datetime_fifteen_minutes_neq ?datetime_fifteen_minutes_notin
    ?datetime_five_minutes ?datetime_five_minutes_geq ?datetime_five_minutes_gt
    ?datetime_five_minutes_in ?datetime_five_minutes_leq
    ?datetime_five_minutes_lt ?datetime_five_minutes_neq
    ?datetime_five_minutes_notin ?datetime_hour ?datetime_hour_geq
    ?datetime_hour_gt ?datetime_hour_in ?datetime_hour_leq ?datetime_hour_lt
    ?datetime_hour_neq ?datetime_hour_notin ?datetime_minute
    ?datetime_minute_geq ?datetime_minute_gt ?datetime_minute_in
    ?datetime_minute_leq ?datetime_minute_lt ?datetime_minute_neq
    ?datetime_minute_notin ?datetime_six_hours ?datetime_six_hours_geq
    ?datetime_six_hours_gt ?datetime_six_hours_in ?datetime_six_hours_leq
    ?datetime_six_hours_lt ?datetime_six_hours_neq ?datetime_six_hours_notin
    ?datetime_geq ?datetime_gt ?datetime_in ?datetime_leq ?datetime_lt
    ?datetime_neq ?datetime_notin ?error_code ?error_code_geq ?error_code_gt
    ?error_code_in ?error_code_leq ?error_code_lt ?error_code_neq
    ?error_code_notin ?inference_time_ms ?inference_time_ms_geq
    ?inference_time_ms_gt ?inference_time_ms_in ?inference_time_ms_leq
    ?inference_time_ms_lt ?inference_time_ms_neq ?inference_time_ms_notin
    ?model_id ?model_id_geq ?model_id_gt ?model_id_ilike ?model_id_in
    ?model_id_leq ?model_id_like ?model_id_lt ?model_id_neq ?model_id_notin
    ?model_id_notlike ?model_is_beta ?model_is_beta_geq ?model_is_beta_gt
    ?model_is_beta_in ?model_is_beta_leq ?model_is_beta_lt ?model_is_beta_neq
    ?model_is_beta_notin ?neurons ?neurons_geq ?neurons_gt ?neurons_in
    ?neurons_leq ?neurons_lt ?neurons_neq ?neurons_notin ?request_bytes_in
    ?request_bytes_in_geq ?request_bytes_in_gt ?request_bytes_in_in
    ?request_bytes_in_leq ?request_bytes_in_lt ?request_bytes_in_neq
    ?request_bytes_in_notin ?request_bytes_out ?request_bytes_out_geq
    ?request_bytes_out_gt ?request_bytes_out_in ?request_bytes_out_leq
    ?request_bytes_out_lt ?request_bytes_out_neq ?request_bytes_out_notin
    ?request_source ?request_source_geq ?request_source_gt ?request_source_ilike
    ?request_source_in ?request_source_leq ?request_source_like
    ?request_source_lt ?request_source_neq ?request_source_notin
    ?request_source_notlike ?tag ?tag_geq ?tag_gt ?tag_ilike ?tag_in ?tag_leq
    ?tag_like ?tag_lt ?tag_neq ?tag_notin ?tag_notlike () : t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types.account_ai_inference_adaptive_groups_filter_input_object list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types.account_ai_inference_adaptive_groups_filter_input_object list
            option);
      Input.opt "costMetricName1" Jsont.string cost_metric_name1;
      Input.opt "costMetricName1_geq" Jsont.string cost_metric_name1_geq;
      Input.opt "costMetricName1_gt" Jsont.string cost_metric_name1_gt;
      Input.opt "costMetricName1_ilike" Jsont.string cost_metric_name1_ilike;
      Input.opt "costMetricName1_in" (Jsont.list Jsont.string)
        cost_metric_name1_in;
      Input.opt "costMetricName1_leq" Jsont.string cost_metric_name1_leq;
      Input.opt "costMetricName1_like" Jsont.string cost_metric_name1_like;
      Input.opt "costMetricName1_lt" Jsont.string cost_metric_name1_lt;
      Input.opt "costMetricName1_neq" Jsont.string cost_metric_name1_neq;
      Input.opt "costMetricName1_notin" (Jsont.list Jsont.string)
        cost_metric_name1_notin;
      Input.opt "costMetricName1_notlike" Jsont.string cost_metric_name1_notlike;
      Input.opt "costMetricName2" Jsont.string cost_metric_name2;
      Input.opt "costMetricName2_geq" Jsont.string cost_metric_name2_geq;
      Input.opt "costMetricName2_gt" Jsont.string cost_metric_name2_gt;
      Input.opt "costMetricName2_ilike" Jsont.string cost_metric_name2_ilike;
      Input.opt "costMetricName2_in" (Jsont.list Jsont.string)
        cost_metric_name2_in;
      Input.opt "costMetricName2_leq" Jsont.string cost_metric_name2_leq;
      Input.opt "costMetricName2_like" Jsont.string cost_metric_name2_like;
      Input.opt "costMetricName2_lt" Jsont.string cost_metric_name2_lt;
      Input.opt "costMetricName2_neq" Jsont.string cost_metric_name2_neq;
      Input.opt "costMetricName2_notin" (Jsont.list Jsont.string)
        cost_metric_name2_notin;
      Input.opt "costMetricName2_notlike" Jsont.string cost_metric_name2_notlike;
      Input.opt "costMetricValue1" Jsont.number cost_metric_value1;
      Input.opt "costMetricValue1_geq" Jsont.number cost_metric_value1_geq;
      Input.opt "costMetricValue1_gt" Jsont.number cost_metric_value1_gt;
      Input.opt "costMetricValue1_in" (Jsont.list Jsont.number)
        cost_metric_value1_in;
      Input.opt "costMetricValue1_leq" Jsont.number cost_metric_value1_leq;
      Input.opt "costMetricValue1_lt" Jsont.number cost_metric_value1_lt;
      Input.opt "costMetricValue1_neq" Jsont.number cost_metric_value1_neq;
      Input.opt "costMetricValue1_notin" (Jsont.list Jsont.number)
        cost_metric_value1_notin;
      Input.opt "costMetricValue2" Jsont.number cost_metric_value2;
      Input.opt "costMetricValue2_geq" Jsont.number cost_metric_value2_geq;
      Input.opt "costMetricValue2_gt" Jsont.number cost_metric_value2_gt;
      Input.opt "costMetricValue2_in" (Jsont.list Jsont.number)
        cost_metric_value2_in;
      Input.opt "costMetricValue2_leq" Jsont.number cost_metric_value2_leq;
      Input.opt "costMetricValue2_lt" Jsont.number cost_metric_value2_lt;
      Input.opt "costMetricValue2_neq" Jsont.number cost_metric_value2_neq;
      Input.opt "costMetricValue2_notin" (Jsont.list Jsont.number)
        cost_metric_value2_notin;
      Input.opt "date" Scalar.date date;
      Input.opt "date_geq" Scalar.date date_geq;
      Input.opt "date_gt" Scalar.date date_gt;
      Input.opt "date_in" (Jsont.list Scalar.date) date_in;
      Input.opt "date_leq" Scalar.date date_leq;
      Input.opt "date_lt" Scalar.date date_lt;
      Input.opt "date_neq" Scalar.date date_neq;
      Input.opt "date_notin" (Jsont.list Scalar.date) date_notin;
      Input.opt "datetime" Scalar.date_time datetime;
      Input.opt "datetimeFifteenMinutes" Scalar.date_time
        datetime_fifteen_minutes;
      Input.opt "datetimeFifteenMinutes_geq" Scalar.date_time
        datetime_fifteen_minutes_geq;
      Input.opt "datetimeFifteenMinutes_gt" Scalar.date_time
        datetime_fifteen_minutes_gt;
      Input.opt "datetimeFifteenMinutes_in"
        (Jsont.list Scalar.date_time)
        datetime_fifteen_minutes_in;
      Input.opt "datetimeFifteenMinutes_leq" Scalar.date_time
        datetime_fifteen_minutes_leq;
      Input.opt "datetimeFifteenMinutes_lt" Scalar.date_time
        datetime_fifteen_minutes_lt;
      Input.opt "datetimeFifteenMinutes_neq" Scalar.date_time
        datetime_fifteen_minutes_neq;
      Input.opt "datetimeFifteenMinutes_notin"
        (Jsont.list Scalar.date_time)
        datetime_fifteen_minutes_notin;
      Input.opt "datetimeFiveMinutes" Scalar.date_time datetime_five_minutes;
      Input.opt "datetimeFiveMinutes_geq" Scalar.date_time
        datetime_five_minutes_geq;
      Input.opt "datetimeFiveMinutes_gt" Scalar.date_time
        datetime_five_minutes_gt;
      Input.opt "datetimeFiveMinutes_in"
        (Jsont.list Scalar.date_time)
        datetime_five_minutes_in;
      Input.opt "datetimeFiveMinutes_leq" Scalar.date_time
        datetime_five_minutes_leq;
      Input.opt "datetimeFiveMinutes_lt" Scalar.date_time
        datetime_five_minutes_lt;
      Input.opt "datetimeFiveMinutes_neq" Scalar.date_time
        datetime_five_minutes_neq;
      Input.opt "datetimeFiveMinutes_notin"
        (Jsont.list Scalar.date_time)
        datetime_five_minutes_notin;
      Input.opt "datetimeHour" Scalar.date_time datetime_hour;
      Input.opt "datetimeHour_geq" Scalar.date_time datetime_hour_geq;
      Input.opt "datetimeHour_gt" Scalar.date_time datetime_hour_gt;
      Input.opt "datetimeHour_in" (Jsont.list Scalar.date_time) datetime_hour_in;
      Input.opt "datetimeHour_leq" Scalar.date_time datetime_hour_leq;
      Input.opt "datetimeHour_lt" Scalar.date_time datetime_hour_lt;
      Input.opt "datetimeHour_neq" Scalar.date_time datetime_hour_neq;
      Input.opt "datetimeHour_notin"
        (Jsont.list Scalar.date_time)
        datetime_hour_notin;
      Input.opt "datetimeMinute" Scalar.date_time datetime_minute;
      Input.opt "datetimeMinute_geq" Scalar.date_time datetime_minute_geq;
      Input.opt "datetimeMinute_gt" Scalar.date_time datetime_minute_gt;
      Input.opt "datetimeMinute_in"
        (Jsont.list Scalar.date_time)
        datetime_minute_in;
      Input.opt "datetimeMinute_leq" Scalar.date_time datetime_minute_leq;
      Input.opt "datetimeMinute_lt" Scalar.date_time datetime_minute_lt;
      Input.opt "datetimeMinute_neq" Scalar.date_time datetime_minute_neq;
      Input.opt "datetimeMinute_notin"
        (Jsont.list Scalar.date_time)
        datetime_minute_notin;
      Input.opt "datetimeSixHours" Scalar.date_time datetime_six_hours;
      Input.opt "datetimeSixHours_geq" Scalar.date_time datetime_six_hours_geq;
      Input.opt "datetimeSixHours_gt" Scalar.date_time datetime_six_hours_gt;
      Input.opt "datetimeSixHours_in"
        (Jsont.list Scalar.date_time)
        datetime_six_hours_in;
      Input.opt "datetimeSixHours_leq" Scalar.date_time datetime_six_hours_leq;
      Input.opt "datetimeSixHours_lt" Scalar.date_time datetime_six_hours_lt;
      Input.opt "datetimeSixHours_neq" Scalar.date_time datetime_six_hours_neq;
      Input.opt "datetimeSixHours_notin"
        (Jsont.list Scalar.date_time)
        datetime_six_hours_notin;
      Input.opt "datetime_geq" Scalar.date_time datetime_geq;
      Input.opt "datetime_gt" Scalar.date_time datetime_gt;
      Input.opt "datetime_in" (Jsont.list Scalar.date_time) datetime_in;
      Input.opt "datetime_leq" Scalar.date_time datetime_leq;
      Input.opt "datetime_lt" Scalar.date_time datetime_lt;
      Input.opt "datetime_neq" Scalar.date_time datetime_neq;
      Input.opt "datetime_notin" (Jsont.list Scalar.date_time) datetime_notin;
      Input.opt "errorCode" Scalar.int error_code;
      Input.opt "errorCode_geq" Scalar.int error_code_geq;
      Input.opt "errorCode_gt" Scalar.int error_code_gt;
      Input.opt "errorCode_in" (Jsont.list Scalar.int) error_code_in;
      Input.opt "errorCode_leq" Scalar.int error_code_leq;
      Input.opt "errorCode_lt" Scalar.int error_code_lt;
      Input.opt "errorCode_neq" Scalar.int error_code_neq;
      Input.opt "errorCode_notin" (Jsont.list Scalar.int) error_code_notin;
      Input.opt "inferenceTimeMs" Scalar.int inference_time_ms;
      Input.opt "inferenceTimeMs_geq" Scalar.int inference_time_ms_geq;
      Input.opt "inferenceTimeMs_gt" Scalar.int inference_time_ms_gt;
      Input.opt "inferenceTimeMs_in" (Jsont.list Scalar.int)
        inference_time_ms_in;
      Input.opt "inferenceTimeMs_leq" Scalar.int inference_time_ms_leq;
      Input.opt "inferenceTimeMs_lt" Scalar.int inference_time_ms_lt;
      Input.opt "inferenceTimeMs_neq" Scalar.int inference_time_ms_neq;
      Input.opt "inferenceTimeMs_notin" (Jsont.list Scalar.int)
        inference_time_ms_notin;
      Input.opt "modelId" Jsont.string model_id;
      Input.opt "modelId_geq" Jsont.string model_id_geq;
      Input.opt "modelId_gt" Jsont.string model_id_gt;
      Input.opt "modelId_ilike" Jsont.string model_id_ilike;
      Input.opt "modelId_in" (Jsont.list Jsont.string) model_id_in;
      Input.opt "modelId_leq" Jsont.string model_id_leq;
      Input.opt "modelId_like" Jsont.string model_id_like;
      Input.opt "modelId_lt" Jsont.string model_id_lt;
      Input.opt "modelId_neq" Jsont.string model_id_neq;
      Input.opt "modelId_notin" (Jsont.list Jsont.string) model_id_notin;
      Input.opt "modelId_notlike" Jsont.string model_id_notlike;
      Input.opt "modelIsBeta" Jsont.int model_is_beta;
      Input.opt "modelIsBeta_geq" Jsont.int model_is_beta_geq;
      Input.opt "modelIsBeta_gt" Jsont.int model_is_beta_gt;
      Input.opt "modelIsBeta_in" Jsont.string model_is_beta_in;
      Input.opt "modelIsBeta_leq" Jsont.int model_is_beta_leq;
      Input.opt "modelIsBeta_lt" Jsont.int model_is_beta_lt;
      Input.opt "modelIsBeta_neq" Jsont.int model_is_beta_neq;
      Input.opt "modelIsBeta_notin" Jsont.string model_is_beta_notin;
      Input.opt "neurons" Jsont.number neurons;
      Input.opt "neurons_geq" Jsont.number neurons_geq;
      Input.opt "neurons_gt" Jsont.number neurons_gt;
      Input.opt "neurons_in" (Jsont.list Jsont.number) neurons_in;
      Input.opt "neurons_leq" Jsont.number neurons_leq;
      Input.opt "neurons_lt" Jsont.number neurons_lt;
      Input.opt "neurons_neq" Jsont.number neurons_neq;
      Input.opt "neurons_notin" (Jsont.list Jsont.number) neurons_notin;
      Input.opt "requestBytesIn" Scalar.int request_bytes_in;
      Input.opt "requestBytesIn_geq" Scalar.int request_bytes_in_geq;
      Input.opt "requestBytesIn_gt" Scalar.int request_bytes_in_gt;
      Input.opt "requestBytesIn_in" (Jsont.list Scalar.int) request_bytes_in_in;
      Input.opt "requestBytesIn_leq" Scalar.int request_bytes_in_leq;
      Input.opt "requestBytesIn_lt" Scalar.int request_bytes_in_lt;
      Input.opt "requestBytesIn_neq" Scalar.int request_bytes_in_neq;
      Input.opt "requestBytesIn_notin" (Jsont.list Scalar.int)
        request_bytes_in_notin;
      Input.opt "requestBytesOut" Scalar.int request_bytes_out;
      Input.opt "requestBytesOut_geq" Scalar.int request_bytes_out_geq;
      Input.opt "requestBytesOut_gt" Scalar.int request_bytes_out_gt;
      Input.opt "requestBytesOut_in" (Jsont.list Scalar.int)
        request_bytes_out_in;
      Input.opt "requestBytesOut_leq" Scalar.int request_bytes_out_leq;
      Input.opt "requestBytesOut_lt" Scalar.int request_bytes_out_lt;
      Input.opt "requestBytesOut_neq" Scalar.int request_bytes_out_neq;
      Input.opt "requestBytesOut_notin" (Jsont.list Scalar.int)
        request_bytes_out_notin;
      Input.opt "requestSource" Jsont.string request_source;
      Input.opt "requestSource_geq" Jsont.string request_source_geq;
      Input.opt "requestSource_gt" Jsont.string request_source_gt;
      Input.opt "requestSource_ilike" Jsont.string request_source_ilike;
      Input.opt "requestSource_in" (Jsont.list Jsont.string) request_source_in;
      Input.opt "requestSource_leq" Jsont.string request_source_leq;
      Input.opt "requestSource_like" Jsont.string request_source_like;
      Input.opt "requestSource_lt" Jsont.string request_source_lt;
      Input.opt "requestSource_neq" Jsont.string request_source_neq;
      Input.opt "requestSource_notin" (Jsont.list Jsont.string)
        request_source_notin;
      Input.opt "requestSource_notlike" Jsont.string request_source_notlike;
      Input.opt "tag" Jsont.string tag;
      Input.opt "tag_geq" Jsont.string tag_geq;
      Input.opt "tag_gt" Jsont.string tag_gt;
      Input.opt "tag_ilike" Jsont.string tag_ilike;
      Input.opt "tag_in" (Jsont.list Jsont.string) tag_in;
      Input.opt "tag_leq" Jsont.string tag_leq;
      Input.opt "tag_like" Jsont.string tag_like;
      Input.opt "tag_lt" Jsont.string tag_lt;
      Input.opt "tag_neq" Jsont.string tag_neq;
      Input.opt "tag_notin" (Jsont.list Jsont.string) tag_notin;
      Input.opt "tag_notlike" Jsont.string tag_notlike;
    ]

(** [clear_and_ t] is [t] with [AND] set to [null]. *)
let clear_and_ (t : t) : t = Input.clear "AND" t

(** [clear_or_ t] is [t] with [OR] set to [null]. *)
let clear_or_ (t : t) : t = Input.clear "OR" t

(** [clear_cost_metric_name1 t] is [t] with [costMetricName1] set to [null]. *)
let clear_cost_metric_name1 (t : t) : t = Input.clear "costMetricName1" t

(** [clear_cost_metric_name1_geq t] is [t] with [costMetricName1_geq] set to
    [null]. *)
let clear_cost_metric_name1_geq (t : t) : t =
  Input.clear "costMetricName1_geq" t

(** [clear_cost_metric_name1_gt t] is [t] with [costMetricName1_gt] set to
    [null]. *)
let clear_cost_metric_name1_gt (t : t) : t = Input.clear "costMetricName1_gt" t

(** [clear_cost_metric_name1_ilike t] is [t] with [costMetricName1_ilike] set to
    [null]. *)
let clear_cost_metric_name1_ilike (t : t) : t =
  Input.clear "costMetricName1_ilike" t

(** [clear_cost_metric_name1_in t] is [t] with [costMetricName1_in] set to
    [null]. *)
let clear_cost_metric_name1_in (t : t) : t = Input.clear "costMetricName1_in" t

(** [clear_cost_metric_name1_leq t] is [t] with [costMetricName1_leq] set to
    [null]. *)
let clear_cost_metric_name1_leq (t : t) : t =
  Input.clear "costMetricName1_leq" t

(** [clear_cost_metric_name1_like t] is [t] with [costMetricName1_like] set to
    [null]. *)
let clear_cost_metric_name1_like (t : t) : t =
  Input.clear "costMetricName1_like" t

(** [clear_cost_metric_name1_lt t] is [t] with [costMetricName1_lt] set to
    [null]. *)
let clear_cost_metric_name1_lt (t : t) : t = Input.clear "costMetricName1_lt" t

(** [clear_cost_metric_name1_neq t] is [t] with [costMetricName1_neq] set to
    [null]. *)
let clear_cost_metric_name1_neq (t : t) : t =
  Input.clear "costMetricName1_neq" t

(** [clear_cost_metric_name1_notin t] is [t] with [costMetricName1_notin] set to
    [null]. *)
let clear_cost_metric_name1_notin (t : t) : t =
  Input.clear "costMetricName1_notin" t

(** [clear_cost_metric_name1_notlike t] is [t] with [costMetricName1_notlike]
    set to [null]. *)
let clear_cost_metric_name1_notlike (t : t) : t =
  Input.clear "costMetricName1_notlike" t

(** [clear_cost_metric_name2 t] is [t] with [costMetricName2] set to [null]. *)
let clear_cost_metric_name2 (t : t) : t = Input.clear "costMetricName2" t

(** [clear_cost_metric_name2_geq t] is [t] with [costMetricName2_geq] set to
    [null]. *)
let clear_cost_metric_name2_geq (t : t) : t =
  Input.clear "costMetricName2_geq" t

(** [clear_cost_metric_name2_gt t] is [t] with [costMetricName2_gt] set to
    [null]. *)
let clear_cost_metric_name2_gt (t : t) : t = Input.clear "costMetricName2_gt" t

(** [clear_cost_metric_name2_ilike t] is [t] with [costMetricName2_ilike] set to
    [null]. *)
let clear_cost_metric_name2_ilike (t : t) : t =
  Input.clear "costMetricName2_ilike" t

(** [clear_cost_metric_name2_in t] is [t] with [costMetricName2_in] set to
    [null]. *)
let clear_cost_metric_name2_in (t : t) : t = Input.clear "costMetricName2_in" t

(** [clear_cost_metric_name2_leq t] is [t] with [costMetricName2_leq] set to
    [null]. *)
let clear_cost_metric_name2_leq (t : t) : t =
  Input.clear "costMetricName2_leq" t

(** [clear_cost_metric_name2_like t] is [t] with [costMetricName2_like] set to
    [null]. *)
let clear_cost_metric_name2_like (t : t) : t =
  Input.clear "costMetricName2_like" t

(** [clear_cost_metric_name2_lt t] is [t] with [costMetricName2_lt] set to
    [null]. *)
let clear_cost_metric_name2_lt (t : t) : t = Input.clear "costMetricName2_lt" t

(** [clear_cost_metric_name2_neq t] is [t] with [costMetricName2_neq] set to
    [null]. *)
let clear_cost_metric_name2_neq (t : t) : t =
  Input.clear "costMetricName2_neq" t

(** [clear_cost_metric_name2_notin t] is [t] with [costMetricName2_notin] set to
    [null]. *)
let clear_cost_metric_name2_notin (t : t) : t =
  Input.clear "costMetricName2_notin" t

(** [clear_cost_metric_name2_notlike t] is [t] with [costMetricName2_notlike]
    set to [null]. *)
let clear_cost_metric_name2_notlike (t : t) : t =
  Input.clear "costMetricName2_notlike" t

(** [clear_cost_metric_value1 t] is [t] with [costMetricValue1] set to [null].
*)
let clear_cost_metric_value1 (t : t) : t = Input.clear "costMetricValue1" t

(** [clear_cost_metric_value1_geq t] is [t] with [costMetricValue1_geq] set to
    [null]. *)
let clear_cost_metric_value1_geq (t : t) : t =
  Input.clear "costMetricValue1_geq" t

(** [clear_cost_metric_value1_gt t] is [t] with [costMetricValue1_gt] set to
    [null]. *)
let clear_cost_metric_value1_gt (t : t) : t =
  Input.clear "costMetricValue1_gt" t

(** [clear_cost_metric_value1_in t] is [t] with [costMetricValue1_in] set to
    [null]. *)
let clear_cost_metric_value1_in (t : t) : t =
  Input.clear "costMetricValue1_in" t

(** [clear_cost_metric_value1_leq t] is [t] with [costMetricValue1_leq] set to
    [null]. *)
let clear_cost_metric_value1_leq (t : t) : t =
  Input.clear "costMetricValue1_leq" t

(** [clear_cost_metric_value1_lt t] is [t] with [costMetricValue1_lt] set to
    [null]. *)
let clear_cost_metric_value1_lt (t : t) : t =
  Input.clear "costMetricValue1_lt" t

(** [clear_cost_metric_value1_neq t] is [t] with [costMetricValue1_neq] set to
    [null]. *)
let clear_cost_metric_value1_neq (t : t) : t =
  Input.clear "costMetricValue1_neq" t

(** [clear_cost_metric_value1_notin t] is [t] with [costMetricValue1_notin] set
    to [null]. *)
let clear_cost_metric_value1_notin (t : t) : t =
  Input.clear "costMetricValue1_notin" t

(** [clear_cost_metric_value2 t] is [t] with [costMetricValue2] set to [null].
*)
let clear_cost_metric_value2 (t : t) : t = Input.clear "costMetricValue2" t

(** [clear_cost_metric_value2_geq t] is [t] with [costMetricValue2_geq] set to
    [null]. *)
let clear_cost_metric_value2_geq (t : t) : t =
  Input.clear "costMetricValue2_geq" t

(** [clear_cost_metric_value2_gt t] is [t] with [costMetricValue2_gt] set to
    [null]. *)
let clear_cost_metric_value2_gt (t : t) : t =
  Input.clear "costMetricValue2_gt" t

(** [clear_cost_metric_value2_in t] is [t] with [costMetricValue2_in] set to
    [null]. *)
let clear_cost_metric_value2_in (t : t) : t =
  Input.clear "costMetricValue2_in" t

(** [clear_cost_metric_value2_leq t] is [t] with [costMetricValue2_leq] set to
    [null]. *)
let clear_cost_metric_value2_leq (t : t) : t =
  Input.clear "costMetricValue2_leq" t

(** [clear_cost_metric_value2_lt t] is [t] with [costMetricValue2_lt] set to
    [null]. *)
let clear_cost_metric_value2_lt (t : t) : t =
  Input.clear "costMetricValue2_lt" t

(** [clear_cost_metric_value2_neq t] is [t] with [costMetricValue2_neq] set to
    [null]. *)
let clear_cost_metric_value2_neq (t : t) : t =
  Input.clear "costMetricValue2_neq" t

(** [clear_cost_metric_value2_notin t] is [t] with [costMetricValue2_notin] set
    to [null]. *)
let clear_cost_metric_value2_notin (t : t) : t =
  Input.clear "costMetricValue2_notin" t

(** [clear_date t] is [t] with [date] set to [null]. *)
let clear_date (t : t) : t = Input.clear "date" t

(** [clear_date_geq t] is [t] with [date_geq] set to [null]. *)
let clear_date_geq (t : t) : t = Input.clear "date_geq" t

(** [clear_date_gt t] is [t] with [date_gt] set to [null]. *)
let clear_date_gt (t : t) : t = Input.clear "date_gt" t

(** [clear_date_in t] is [t] with [date_in] set to [null]. *)
let clear_date_in (t : t) : t = Input.clear "date_in" t

(** [clear_date_leq t] is [t] with [date_leq] set to [null]. *)
let clear_date_leq (t : t) : t = Input.clear "date_leq" t

(** [clear_date_lt t] is [t] with [date_lt] set to [null]. *)
let clear_date_lt (t : t) : t = Input.clear "date_lt" t

(** [clear_date_neq t] is [t] with [date_neq] set to [null]. *)
let clear_date_neq (t : t) : t = Input.clear "date_neq" t

(** [clear_date_notin t] is [t] with [date_notin] set to [null]. *)
let clear_date_notin (t : t) : t = Input.clear "date_notin" t

(** [clear_datetime t] is [t] with [datetime] set to [null]. *)
let clear_datetime (t : t) : t = Input.clear "datetime" t

(** [clear_datetime_fifteen_minutes t] is [t] with [datetimeFifteenMinutes] set
    to [null]. *)
let clear_datetime_fifteen_minutes (t : t) : t =
  Input.clear "datetimeFifteenMinutes" t

(** [clear_datetime_fifteen_minutes_geq t] is [t] with
    [datetimeFifteenMinutes_geq] set to [null]. *)
let clear_datetime_fifteen_minutes_geq (t : t) : t =
  Input.clear "datetimeFifteenMinutes_geq" t

(** [clear_datetime_fifteen_minutes_gt t] is [t] with
    [datetimeFifteenMinutes_gt] set to [null]. *)
let clear_datetime_fifteen_minutes_gt (t : t) : t =
  Input.clear "datetimeFifteenMinutes_gt" t

(** [clear_datetime_fifteen_minutes_in t] is [t] with
    [datetimeFifteenMinutes_in] set to [null]. *)
let clear_datetime_fifteen_minutes_in (t : t) : t =
  Input.clear "datetimeFifteenMinutes_in" t

(** [clear_datetime_fifteen_minutes_leq t] is [t] with
    [datetimeFifteenMinutes_leq] set to [null]. *)
let clear_datetime_fifteen_minutes_leq (t : t) : t =
  Input.clear "datetimeFifteenMinutes_leq" t

(** [clear_datetime_fifteen_minutes_lt t] is [t] with
    [datetimeFifteenMinutes_lt] set to [null]. *)
let clear_datetime_fifteen_minutes_lt (t : t) : t =
  Input.clear "datetimeFifteenMinutes_lt" t

(** [clear_datetime_fifteen_minutes_neq t] is [t] with
    [datetimeFifteenMinutes_neq] set to [null]. *)
let clear_datetime_fifteen_minutes_neq (t : t) : t =
  Input.clear "datetimeFifteenMinutes_neq" t

(** [clear_datetime_fifteen_minutes_notin t] is [t] with
    [datetimeFifteenMinutes_notin] set to [null]. *)
let clear_datetime_fifteen_minutes_notin (t : t) : t =
  Input.clear "datetimeFifteenMinutes_notin" t

(** [clear_datetime_five_minutes t] is [t] with [datetimeFiveMinutes] set to
    [null]. *)
let clear_datetime_five_minutes (t : t) : t =
  Input.clear "datetimeFiveMinutes" t

(** [clear_datetime_five_minutes_geq t] is [t] with [datetimeFiveMinutes_geq]
    set to [null]. *)
let clear_datetime_five_minutes_geq (t : t) : t =
  Input.clear "datetimeFiveMinutes_geq" t

(** [clear_datetime_five_minutes_gt t] is [t] with [datetimeFiveMinutes_gt] set
    to [null]. *)
let clear_datetime_five_minutes_gt (t : t) : t =
  Input.clear "datetimeFiveMinutes_gt" t

(** [clear_datetime_five_minutes_in t] is [t] with [datetimeFiveMinutes_in] set
    to [null]. *)
let clear_datetime_five_minutes_in (t : t) : t =
  Input.clear "datetimeFiveMinutes_in" t

(** [clear_datetime_five_minutes_leq t] is [t] with [datetimeFiveMinutes_leq]
    set to [null]. *)
let clear_datetime_five_minutes_leq (t : t) : t =
  Input.clear "datetimeFiveMinutes_leq" t

(** [clear_datetime_five_minutes_lt t] is [t] with [datetimeFiveMinutes_lt] set
    to [null]. *)
let clear_datetime_five_minutes_lt (t : t) : t =
  Input.clear "datetimeFiveMinutes_lt" t

(** [clear_datetime_five_minutes_neq t] is [t] with [datetimeFiveMinutes_neq]
    set to [null]. *)
let clear_datetime_five_minutes_neq (t : t) : t =
  Input.clear "datetimeFiveMinutes_neq" t

(** [clear_datetime_five_minutes_notin t] is [t] with
    [datetimeFiveMinutes_notin] set to [null]. *)
let clear_datetime_five_minutes_notin (t : t) : t =
  Input.clear "datetimeFiveMinutes_notin" t

(** [clear_datetime_hour t] is [t] with [datetimeHour] set to [null]. *)
let clear_datetime_hour (t : t) : t = Input.clear "datetimeHour" t

(** [clear_datetime_hour_geq t] is [t] with [datetimeHour_geq] set to [null]. *)
let clear_datetime_hour_geq (t : t) : t = Input.clear "datetimeHour_geq" t

(** [clear_datetime_hour_gt t] is [t] with [datetimeHour_gt] set to [null]. *)
let clear_datetime_hour_gt (t : t) : t = Input.clear "datetimeHour_gt" t

(** [clear_datetime_hour_in t] is [t] with [datetimeHour_in] set to [null]. *)
let clear_datetime_hour_in (t : t) : t = Input.clear "datetimeHour_in" t

(** [clear_datetime_hour_leq t] is [t] with [datetimeHour_leq] set to [null]. *)
let clear_datetime_hour_leq (t : t) : t = Input.clear "datetimeHour_leq" t

(** [clear_datetime_hour_lt t] is [t] with [datetimeHour_lt] set to [null]. *)
let clear_datetime_hour_lt (t : t) : t = Input.clear "datetimeHour_lt" t

(** [clear_datetime_hour_neq t] is [t] with [datetimeHour_neq] set to [null]. *)
let clear_datetime_hour_neq (t : t) : t = Input.clear "datetimeHour_neq" t

(** [clear_datetime_hour_notin t] is [t] with [datetimeHour_notin] set to
    [null]. *)
let clear_datetime_hour_notin (t : t) : t = Input.clear "datetimeHour_notin" t

(** [clear_datetime_minute t] is [t] with [datetimeMinute] set to [null]. *)
let clear_datetime_minute (t : t) : t = Input.clear "datetimeMinute" t

(** [clear_datetime_minute_geq t] is [t] with [datetimeMinute_geq] set to
    [null]. *)
let clear_datetime_minute_geq (t : t) : t = Input.clear "datetimeMinute_geq" t

(** [clear_datetime_minute_gt t] is [t] with [datetimeMinute_gt] set to [null].
*)
let clear_datetime_minute_gt (t : t) : t = Input.clear "datetimeMinute_gt" t

(** [clear_datetime_minute_in t] is [t] with [datetimeMinute_in] set to [null].
*)
let clear_datetime_minute_in (t : t) : t = Input.clear "datetimeMinute_in" t

(** [clear_datetime_minute_leq t] is [t] with [datetimeMinute_leq] set to
    [null]. *)
let clear_datetime_minute_leq (t : t) : t = Input.clear "datetimeMinute_leq" t

(** [clear_datetime_minute_lt t] is [t] with [datetimeMinute_lt] set to [null].
*)
let clear_datetime_minute_lt (t : t) : t = Input.clear "datetimeMinute_lt" t

(** [clear_datetime_minute_neq t] is [t] with [datetimeMinute_neq] set to
    [null]. *)
let clear_datetime_minute_neq (t : t) : t = Input.clear "datetimeMinute_neq" t

(** [clear_datetime_minute_notin t] is [t] with [datetimeMinute_notin] set to
    [null]. *)
let clear_datetime_minute_notin (t : t) : t =
  Input.clear "datetimeMinute_notin" t

(** [clear_datetime_six_hours t] is [t] with [datetimeSixHours] set to [null].
*)
let clear_datetime_six_hours (t : t) : t = Input.clear "datetimeSixHours" t

(** [clear_datetime_six_hours_geq t] is [t] with [datetimeSixHours_geq] set to
    [null]. *)
let clear_datetime_six_hours_geq (t : t) : t =
  Input.clear "datetimeSixHours_geq" t

(** [clear_datetime_six_hours_gt t] is [t] with [datetimeSixHours_gt] set to
    [null]. *)
let clear_datetime_six_hours_gt (t : t) : t =
  Input.clear "datetimeSixHours_gt" t

(** [clear_datetime_six_hours_in t] is [t] with [datetimeSixHours_in] set to
    [null]. *)
let clear_datetime_six_hours_in (t : t) : t =
  Input.clear "datetimeSixHours_in" t

(** [clear_datetime_six_hours_leq t] is [t] with [datetimeSixHours_leq] set to
    [null]. *)
let clear_datetime_six_hours_leq (t : t) : t =
  Input.clear "datetimeSixHours_leq" t

(** [clear_datetime_six_hours_lt t] is [t] with [datetimeSixHours_lt] set to
    [null]. *)
let clear_datetime_six_hours_lt (t : t) : t =
  Input.clear "datetimeSixHours_lt" t

(** [clear_datetime_six_hours_neq t] is [t] with [datetimeSixHours_neq] set to
    [null]. *)
let clear_datetime_six_hours_neq (t : t) : t =
  Input.clear "datetimeSixHours_neq" t

(** [clear_datetime_six_hours_notin t] is [t] with [datetimeSixHours_notin] set
    to [null]. *)
let clear_datetime_six_hours_notin (t : t) : t =
  Input.clear "datetimeSixHours_notin" t

(** [clear_datetime_geq t] is [t] with [datetime_geq] set to [null]. *)
let clear_datetime_geq (t : t) : t = Input.clear "datetime_geq" t

(** [clear_datetime_gt t] is [t] with [datetime_gt] set to [null]. *)
let clear_datetime_gt (t : t) : t = Input.clear "datetime_gt" t

(** [clear_datetime_in t] is [t] with [datetime_in] set to [null]. *)
let clear_datetime_in (t : t) : t = Input.clear "datetime_in" t

(** [clear_datetime_leq t] is [t] with [datetime_leq] set to [null]. *)
let clear_datetime_leq (t : t) : t = Input.clear "datetime_leq" t

(** [clear_datetime_lt t] is [t] with [datetime_lt] set to [null]. *)
let clear_datetime_lt (t : t) : t = Input.clear "datetime_lt" t

(** [clear_datetime_neq t] is [t] with [datetime_neq] set to [null]. *)
let clear_datetime_neq (t : t) : t = Input.clear "datetime_neq" t

(** [clear_datetime_notin t] is [t] with [datetime_notin] set to [null]. *)
let clear_datetime_notin (t : t) : t = Input.clear "datetime_notin" t

(** [clear_error_code t] is [t] with [errorCode] set to [null]. *)
let clear_error_code (t : t) : t = Input.clear "errorCode" t

(** [clear_error_code_geq t] is [t] with [errorCode_geq] set to [null]. *)
let clear_error_code_geq (t : t) : t = Input.clear "errorCode_geq" t

(** [clear_error_code_gt t] is [t] with [errorCode_gt] set to [null]. *)
let clear_error_code_gt (t : t) : t = Input.clear "errorCode_gt" t

(** [clear_error_code_in t] is [t] with [errorCode_in] set to [null]. *)
let clear_error_code_in (t : t) : t = Input.clear "errorCode_in" t

(** [clear_error_code_leq t] is [t] with [errorCode_leq] set to [null]. *)
let clear_error_code_leq (t : t) : t = Input.clear "errorCode_leq" t

(** [clear_error_code_lt t] is [t] with [errorCode_lt] set to [null]. *)
let clear_error_code_lt (t : t) : t = Input.clear "errorCode_lt" t

(** [clear_error_code_neq t] is [t] with [errorCode_neq] set to [null]. *)
let clear_error_code_neq (t : t) : t = Input.clear "errorCode_neq" t

(** [clear_error_code_notin t] is [t] with [errorCode_notin] set to [null]. *)
let clear_error_code_notin (t : t) : t = Input.clear "errorCode_notin" t

(** [clear_inference_time_ms t] is [t] with [inferenceTimeMs] set to [null]. *)
let clear_inference_time_ms (t : t) : t = Input.clear "inferenceTimeMs" t

(** [clear_inference_time_ms_geq t] is [t] with [inferenceTimeMs_geq] set to
    [null]. *)
let clear_inference_time_ms_geq (t : t) : t =
  Input.clear "inferenceTimeMs_geq" t

(** [clear_inference_time_ms_gt t] is [t] with [inferenceTimeMs_gt] set to
    [null]. *)
let clear_inference_time_ms_gt (t : t) : t = Input.clear "inferenceTimeMs_gt" t

(** [clear_inference_time_ms_in t] is [t] with [inferenceTimeMs_in] set to
    [null]. *)
let clear_inference_time_ms_in (t : t) : t = Input.clear "inferenceTimeMs_in" t

(** [clear_inference_time_ms_leq t] is [t] with [inferenceTimeMs_leq] set to
    [null]. *)
let clear_inference_time_ms_leq (t : t) : t =
  Input.clear "inferenceTimeMs_leq" t

(** [clear_inference_time_ms_lt t] is [t] with [inferenceTimeMs_lt] set to
    [null]. *)
let clear_inference_time_ms_lt (t : t) : t = Input.clear "inferenceTimeMs_lt" t

(** [clear_inference_time_ms_neq t] is [t] with [inferenceTimeMs_neq] set to
    [null]. *)
let clear_inference_time_ms_neq (t : t) : t =
  Input.clear "inferenceTimeMs_neq" t

(** [clear_inference_time_ms_notin t] is [t] with [inferenceTimeMs_notin] set to
    [null]. *)
let clear_inference_time_ms_notin (t : t) : t =
  Input.clear "inferenceTimeMs_notin" t

(** [clear_model_id t] is [t] with [modelId] set to [null]. *)
let clear_model_id (t : t) : t = Input.clear "modelId" t

(** [clear_model_id_geq t] is [t] with [modelId_geq] set to [null]. *)
let clear_model_id_geq (t : t) : t = Input.clear "modelId_geq" t

(** [clear_model_id_gt t] is [t] with [modelId_gt] set to [null]. *)
let clear_model_id_gt (t : t) : t = Input.clear "modelId_gt" t

(** [clear_model_id_ilike t] is [t] with [modelId_ilike] set to [null]. *)
let clear_model_id_ilike (t : t) : t = Input.clear "modelId_ilike" t

(** [clear_model_id_in t] is [t] with [modelId_in] set to [null]. *)
let clear_model_id_in (t : t) : t = Input.clear "modelId_in" t

(** [clear_model_id_leq t] is [t] with [modelId_leq] set to [null]. *)
let clear_model_id_leq (t : t) : t = Input.clear "modelId_leq" t

(** [clear_model_id_like t] is [t] with [modelId_like] set to [null]. *)
let clear_model_id_like (t : t) : t = Input.clear "modelId_like" t

(** [clear_model_id_lt t] is [t] with [modelId_lt] set to [null]. *)
let clear_model_id_lt (t : t) : t = Input.clear "modelId_lt" t

(** [clear_model_id_neq t] is [t] with [modelId_neq] set to [null]. *)
let clear_model_id_neq (t : t) : t = Input.clear "modelId_neq" t

(** [clear_model_id_notin t] is [t] with [modelId_notin] set to [null]. *)
let clear_model_id_notin (t : t) : t = Input.clear "modelId_notin" t

(** [clear_model_id_notlike t] is [t] with [modelId_notlike] set to [null]. *)
let clear_model_id_notlike (t : t) : t = Input.clear "modelId_notlike" t

(** [clear_model_is_beta t] is [t] with [modelIsBeta] set to [null]. *)
let clear_model_is_beta (t : t) : t = Input.clear "modelIsBeta" t

(** [clear_model_is_beta_geq t] is [t] with [modelIsBeta_geq] set to [null]. *)
let clear_model_is_beta_geq (t : t) : t = Input.clear "modelIsBeta_geq" t

(** [clear_model_is_beta_gt t] is [t] with [modelIsBeta_gt] set to [null]. *)
let clear_model_is_beta_gt (t : t) : t = Input.clear "modelIsBeta_gt" t

(** [clear_model_is_beta_in t] is [t] with [modelIsBeta_in] set to [null]. *)
let clear_model_is_beta_in (t : t) : t = Input.clear "modelIsBeta_in" t

(** [clear_model_is_beta_leq t] is [t] with [modelIsBeta_leq] set to [null]. *)
let clear_model_is_beta_leq (t : t) : t = Input.clear "modelIsBeta_leq" t

(** [clear_model_is_beta_lt t] is [t] with [modelIsBeta_lt] set to [null]. *)
let clear_model_is_beta_lt (t : t) : t = Input.clear "modelIsBeta_lt" t

(** [clear_model_is_beta_neq t] is [t] with [modelIsBeta_neq] set to [null]. *)
let clear_model_is_beta_neq (t : t) : t = Input.clear "modelIsBeta_neq" t

(** [clear_model_is_beta_notin t] is [t] with [modelIsBeta_notin] set to [null].
*)
let clear_model_is_beta_notin (t : t) : t = Input.clear "modelIsBeta_notin" t

(** [clear_neurons t] is [t] with [neurons] set to [null]. *)
let clear_neurons (t : t) : t = Input.clear "neurons" t

(** [clear_neurons_geq t] is [t] with [neurons_geq] set to [null]. *)
let clear_neurons_geq (t : t) : t = Input.clear "neurons_geq" t

(** [clear_neurons_gt t] is [t] with [neurons_gt] set to [null]. *)
let clear_neurons_gt (t : t) : t = Input.clear "neurons_gt" t

(** [clear_neurons_in t] is [t] with [neurons_in] set to [null]. *)
let clear_neurons_in (t : t) : t = Input.clear "neurons_in" t

(** [clear_neurons_leq t] is [t] with [neurons_leq] set to [null]. *)
let clear_neurons_leq (t : t) : t = Input.clear "neurons_leq" t

(** [clear_neurons_lt t] is [t] with [neurons_lt] set to [null]. *)
let clear_neurons_lt (t : t) : t = Input.clear "neurons_lt" t

(** [clear_neurons_neq t] is [t] with [neurons_neq] set to [null]. *)
let clear_neurons_neq (t : t) : t = Input.clear "neurons_neq" t

(** [clear_neurons_notin t] is [t] with [neurons_notin] set to [null]. *)
let clear_neurons_notin (t : t) : t = Input.clear "neurons_notin" t

(** [clear_request_bytes_in t] is [t] with [requestBytesIn] set to [null]. *)
let clear_request_bytes_in (t : t) : t = Input.clear "requestBytesIn" t

(** [clear_request_bytes_in_geq t] is [t] with [requestBytesIn_geq] set to
    [null]. *)
let clear_request_bytes_in_geq (t : t) : t = Input.clear "requestBytesIn_geq" t

(** [clear_request_bytes_in_gt t] is [t] with [requestBytesIn_gt] set to [null].
*)
let clear_request_bytes_in_gt (t : t) : t = Input.clear "requestBytesIn_gt" t

(** [clear_request_bytes_in_in t] is [t] with [requestBytesIn_in] set to [null].
*)
let clear_request_bytes_in_in (t : t) : t = Input.clear "requestBytesIn_in" t

(** [clear_request_bytes_in_leq t] is [t] with [requestBytesIn_leq] set to
    [null]. *)
let clear_request_bytes_in_leq (t : t) : t = Input.clear "requestBytesIn_leq" t

(** [clear_request_bytes_in_lt t] is [t] with [requestBytesIn_lt] set to [null].
*)
let clear_request_bytes_in_lt (t : t) : t = Input.clear "requestBytesIn_lt" t

(** [clear_request_bytes_in_neq t] is [t] with [requestBytesIn_neq] set to
    [null]. *)
let clear_request_bytes_in_neq (t : t) : t = Input.clear "requestBytesIn_neq" t

(** [clear_request_bytes_in_notin t] is [t] with [requestBytesIn_notin] set to
    [null]. *)
let clear_request_bytes_in_notin (t : t) : t =
  Input.clear "requestBytesIn_notin" t

(** [clear_request_bytes_out t] is [t] with [requestBytesOut] set to [null]. *)
let clear_request_bytes_out (t : t) : t = Input.clear "requestBytesOut" t

(** [clear_request_bytes_out_geq t] is [t] with [requestBytesOut_geq] set to
    [null]. *)
let clear_request_bytes_out_geq (t : t) : t =
  Input.clear "requestBytesOut_geq" t

(** [clear_request_bytes_out_gt t] is [t] with [requestBytesOut_gt] set to
    [null]. *)
let clear_request_bytes_out_gt (t : t) : t = Input.clear "requestBytesOut_gt" t

(** [clear_request_bytes_out_in t] is [t] with [requestBytesOut_in] set to
    [null]. *)
let clear_request_bytes_out_in (t : t) : t = Input.clear "requestBytesOut_in" t

(** [clear_request_bytes_out_leq t] is [t] with [requestBytesOut_leq] set to
    [null]. *)
let clear_request_bytes_out_leq (t : t) : t =
  Input.clear "requestBytesOut_leq" t

(** [clear_request_bytes_out_lt t] is [t] with [requestBytesOut_lt] set to
    [null]. *)
let clear_request_bytes_out_lt (t : t) : t = Input.clear "requestBytesOut_lt" t

(** [clear_request_bytes_out_neq t] is [t] with [requestBytesOut_neq] set to
    [null]. *)
let clear_request_bytes_out_neq (t : t) : t =
  Input.clear "requestBytesOut_neq" t

(** [clear_request_bytes_out_notin t] is [t] with [requestBytesOut_notin] set to
    [null]. *)
let clear_request_bytes_out_notin (t : t) : t =
  Input.clear "requestBytesOut_notin" t

(** [clear_request_source t] is [t] with [requestSource] set to [null]. *)
let clear_request_source (t : t) : t = Input.clear "requestSource" t

(** [clear_request_source_geq t] is [t] with [requestSource_geq] set to [null].
*)
let clear_request_source_geq (t : t) : t = Input.clear "requestSource_geq" t

(** [clear_request_source_gt t] is [t] with [requestSource_gt] set to [null]. *)
let clear_request_source_gt (t : t) : t = Input.clear "requestSource_gt" t

(** [clear_request_source_ilike t] is [t] with [requestSource_ilike] set to
    [null]. *)
let clear_request_source_ilike (t : t) : t = Input.clear "requestSource_ilike" t

(** [clear_request_source_in t] is [t] with [requestSource_in] set to [null]. *)
let clear_request_source_in (t : t) : t = Input.clear "requestSource_in" t

(** [clear_request_source_leq t] is [t] with [requestSource_leq] set to [null].
*)
let clear_request_source_leq (t : t) : t = Input.clear "requestSource_leq" t

(** [clear_request_source_like t] is [t] with [requestSource_like] set to
    [null]. *)
let clear_request_source_like (t : t) : t = Input.clear "requestSource_like" t

(** [clear_request_source_lt t] is [t] with [requestSource_lt] set to [null]. *)
let clear_request_source_lt (t : t) : t = Input.clear "requestSource_lt" t

(** [clear_request_source_neq t] is [t] with [requestSource_neq] set to [null].
*)
let clear_request_source_neq (t : t) : t = Input.clear "requestSource_neq" t

(** [clear_request_source_notin t] is [t] with [requestSource_notin] set to
    [null]. *)
let clear_request_source_notin (t : t) : t = Input.clear "requestSource_notin" t

(** [clear_request_source_notlike t] is [t] with [requestSource_notlike] set to
    [null]. *)
let clear_request_source_notlike (t : t) : t =
  Input.clear "requestSource_notlike" t

(** [clear_tag t] is [t] with [tag] set to [null]. *)
let clear_tag (t : t) : t = Input.clear "tag" t

(** [clear_tag_geq t] is [t] with [tag_geq] set to [null]. *)
let clear_tag_geq (t : t) : t = Input.clear "tag_geq" t

(** [clear_tag_gt t] is [t] with [tag_gt] set to [null]. *)
let clear_tag_gt (t : t) : t = Input.clear "tag_gt" t

(** [clear_tag_ilike t] is [t] with [tag_ilike] set to [null]. *)
let clear_tag_ilike (t : t) : t = Input.clear "tag_ilike" t

(** [clear_tag_in t] is [t] with [tag_in] set to [null]. *)
let clear_tag_in (t : t) : t = Input.clear "tag_in" t

(** [clear_tag_leq t] is [t] with [tag_leq] set to [null]. *)
let clear_tag_leq (t : t) : t = Input.clear "tag_leq" t

(** [clear_tag_like t] is [t] with [tag_like] set to [null]. *)
let clear_tag_like (t : t) : t = Input.clear "tag_like" t

(** [clear_tag_lt t] is [t] with [tag_lt] set to [null]. *)
let clear_tag_lt (t : t) : t = Input.clear "tag_lt" t

(** [clear_tag_neq t] is [t] with [tag_neq] set to [null]. *)
let clear_tag_neq (t : t) : t = Input.clear "tag_neq" t

(** [clear_tag_notin t] is [t] with [tag_notin] set to [null]. *)
let clear_tag_notin (t : t) : t = Input.clear "tag_notin" t

(** [clear_tag_notlike t] is [t] with [tag_notlike] set to [null]. *)
let clear_tag_notlike (t : t) : t = Input.clear "tag_notlike" t
