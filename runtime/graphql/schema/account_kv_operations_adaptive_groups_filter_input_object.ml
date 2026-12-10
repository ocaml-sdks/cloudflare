(** The input object [AccountKvOperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?action_type ?action_type_geq ?action_type_gt
    ?action_type_ilike ?action_type_in ?action_type_leq ?action_type_like
    ?action_type_lt ?action_type_neq ?action_type_notin ?action_type_notlike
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
    ?datetime_minute_notin ?datetime_geq ?datetime_gt ?datetime_in ?datetime_leq
    ?datetime_lt ?datetime_neq ?datetime_notin ?namespace_id ?namespace_id_geq
    ?namespace_id_gt ?namespace_id_ilike ?namespace_id_in ?namespace_id_leq
    ?namespace_id_like ?namespace_id_lt ?namespace_id_neq ?namespace_id_notin
    ?namespace_id_notlike ?response_status_code ?response_status_code_geq
    ?response_status_code_gt ?response_status_code_in ?response_status_code_leq
    ?response_status_code_lt ?response_status_code_neq
    ?response_status_code_notin ?result ?result_geq ?result_gt ?result_ilike
    ?result_in ?result_leq ?result_like ?result_lt ?result_neq ?result_notin
    ?result_notlike () : t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types.account_kv_operations_adaptive_groups_filter_input_object list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types.account_kv_operations_adaptive_groups_filter_input_object list
            option);
      Input.opt "actionType" Jsont.string action_type;
      Input.opt "actionType_geq" Jsont.string action_type_geq;
      Input.opt "actionType_gt" Jsont.string action_type_gt;
      Input.opt "actionType_ilike" Jsont.string action_type_ilike;
      Input.opt "actionType_in" (Jsont.list Jsont.string) action_type_in;
      Input.opt "actionType_leq" Jsont.string action_type_leq;
      Input.opt "actionType_like" Jsont.string action_type_like;
      Input.opt "actionType_lt" Jsont.string action_type_lt;
      Input.opt "actionType_neq" Jsont.string action_type_neq;
      Input.opt "actionType_notin" (Jsont.list Jsont.string) action_type_notin;
      Input.opt "actionType_notlike" Jsont.string action_type_notlike;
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
      Input.opt "datetime_geq" Scalar.date_time datetime_geq;
      Input.opt "datetime_gt" Scalar.date_time datetime_gt;
      Input.opt "datetime_in" (Jsont.list Scalar.date_time) datetime_in;
      Input.opt "datetime_leq" Scalar.date_time datetime_leq;
      Input.opt "datetime_lt" Scalar.date_time datetime_lt;
      Input.opt "datetime_neq" Scalar.date_time datetime_neq;
      Input.opt "datetime_notin" (Jsont.list Scalar.date_time) datetime_notin;
      Input.opt "namespaceId" Jsont.string namespace_id;
      Input.opt "namespaceId_geq" Jsont.string namespace_id_geq;
      Input.opt "namespaceId_gt" Jsont.string namespace_id_gt;
      Input.opt "namespaceId_ilike" Jsont.string namespace_id_ilike;
      Input.opt "namespaceId_in" (Jsont.list Jsont.string) namespace_id_in;
      Input.opt "namespaceId_leq" Jsont.string namespace_id_leq;
      Input.opt "namespaceId_like" Jsont.string namespace_id_like;
      Input.opt "namespaceId_lt" Jsont.string namespace_id_lt;
      Input.opt "namespaceId_neq" Jsont.string namespace_id_neq;
      Input.opt "namespaceId_notin" (Jsont.list Jsont.string) namespace_id_notin;
      Input.opt "namespaceId_notlike" Jsont.string namespace_id_notlike;
      Input.opt "responseStatusCode" Jsont.int response_status_code;
      Input.opt "responseStatusCode_geq" Jsont.int response_status_code_geq;
      Input.opt "responseStatusCode_gt" Jsont.int response_status_code_gt;
      Input.opt "responseStatusCode_in" (Jsont.list Jsont.int)
        response_status_code_in;
      Input.opt "responseStatusCode_leq" Jsont.int response_status_code_leq;
      Input.opt "responseStatusCode_lt" Jsont.int response_status_code_lt;
      Input.opt "responseStatusCode_neq" Jsont.int response_status_code_neq;
      Input.opt "responseStatusCode_notin" (Jsont.list Jsont.int)
        response_status_code_notin;
      Input.opt "result" Jsont.string result;
      Input.opt "result_geq" Jsont.string result_geq;
      Input.opt "result_gt" Jsont.string result_gt;
      Input.opt "result_ilike" Jsont.string result_ilike;
      Input.opt "result_in" (Jsont.list Jsont.string) result_in;
      Input.opt "result_leq" Jsont.string result_leq;
      Input.opt "result_like" Jsont.string result_like;
      Input.opt "result_lt" Jsont.string result_lt;
      Input.opt "result_neq" Jsont.string result_neq;
      Input.opt "result_notin" (Jsont.list Jsont.string) result_notin;
      Input.opt "result_notlike" Jsont.string result_notlike;
    ]

(** [clear_and_ t] is [t] with [AND] set to [null]. *)
let clear_and_ (t : t) : t = Input.clear "AND" t

(** [clear_or_ t] is [t] with [OR] set to [null]. *)
let clear_or_ (t : t) : t = Input.clear "OR" t

(** [clear_action_type t] is [t] with [actionType] set to [null]. *)
let clear_action_type (t : t) : t = Input.clear "actionType" t

(** [clear_action_type_geq t] is [t] with [actionType_geq] set to [null]. *)
let clear_action_type_geq (t : t) : t = Input.clear "actionType_geq" t

(** [clear_action_type_gt t] is [t] with [actionType_gt] set to [null]. *)
let clear_action_type_gt (t : t) : t = Input.clear "actionType_gt" t

(** [clear_action_type_ilike t] is [t] with [actionType_ilike] set to [null]. *)
let clear_action_type_ilike (t : t) : t = Input.clear "actionType_ilike" t

(** [clear_action_type_in t] is [t] with [actionType_in] set to [null]. *)
let clear_action_type_in (t : t) : t = Input.clear "actionType_in" t

(** [clear_action_type_leq t] is [t] with [actionType_leq] set to [null]. *)
let clear_action_type_leq (t : t) : t = Input.clear "actionType_leq" t

(** [clear_action_type_like t] is [t] with [actionType_like] set to [null]. *)
let clear_action_type_like (t : t) : t = Input.clear "actionType_like" t

(** [clear_action_type_lt t] is [t] with [actionType_lt] set to [null]. *)
let clear_action_type_lt (t : t) : t = Input.clear "actionType_lt" t

(** [clear_action_type_neq t] is [t] with [actionType_neq] set to [null]. *)
let clear_action_type_neq (t : t) : t = Input.clear "actionType_neq" t

(** [clear_action_type_notin t] is [t] with [actionType_notin] set to [null]. *)
let clear_action_type_notin (t : t) : t = Input.clear "actionType_notin" t

(** [clear_action_type_notlike t] is [t] with [actionType_notlike] set to
    [null]. *)
let clear_action_type_notlike (t : t) : t = Input.clear "actionType_notlike" t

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

(** [clear_namespace_id t] is [t] with [namespaceId] set to [null]. *)
let clear_namespace_id (t : t) : t = Input.clear "namespaceId" t

(** [clear_namespace_id_geq t] is [t] with [namespaceId_geq] set to [null]. *)
let clear_namespace_id_geq (t : t) : t = Input.clear "namespaceId_geq" t

(** [clear_namespace_id_gt t] is [t] with [namespaceId_gt] set to [null]. *)
let clear_namespace_id_gt (t : t) : t = Input.clear "namespaceId_gt" t

(** [clear_namespace_id_ilike t] is [t] with [namespaceId_ilike] set to [null].
*)
let clear_namespace_id_ilike (t : t) : t = Input.clear "namespaceId_ilike" t

(** [clear_namespace_id_in t] is [t] with [namespaceId_in] set to [null]. *)
let clear_namespace_id_in (t : t) : t = Input.clear "namespaceId_in" t

(** [clear_namespace_id_leq t] is [t] with [namespaceId_leq] set to [null]. *)
let clear_namespace_id_leq (t : t) : t = Input.clear "namespaceId_leq" t

(** [clear_namespace_id_like t] is [t] with [namespaceId_like] set to [null]. *)
let clear_namespace_id_like (t : t) : t = Input.clear "namespaceId_like" t

(** [clear_namespace_id_lt t] is [t] with [namespaceId_lt] set to [null]. *)
let clear_namespace_id_lt (t : t) : t = Input.clear "namespaceId_lt" t

(** [clear_namespace_id_neq t] is [t] with [namespaceId_neq] set to [null]. *)
let clear_namespace_id_neq (t : t) : t = Input.clear "namespaceId_neq" t

(** [clear_namespace_id_notin t] is [t] with [namespaceId_notin] set to [null].
*)
let clear_namespace_id_notin (t : t) : t = Input.clear "namespaceId_notin" t

(** [clear_namespace_id_notlike t] is [t] with [namespaceId_notlike] set to
    [null]. *)
let clear_namespace_id_notlike (t : t) : t = Input.clear "namespaceId_notlike" t

(** [clear_response_status_code t] is [t] with [responseStatusCode] set to
    [null]. *)
let clear_response_status_code (t : t) : t = Input.clear "responseStatusCode" t

(** [clear_response_status_code_geq t] is [t] with [responseStatusCode_geq] set
    to [null]. *)
let clear_response_status_code_geq (t : t) : t =
  Input.clear "responseStatusCode_geq" t

(** [clear_response_status_code_gt t] is [t] with [responseStatusCode_gt] set to
    [null]. *)
let clear_response_status_code_gt (t : t) : t =
  Input.clear "responseStatusCode_gt" t

(** [clear_response_status_code_in t] is [t] with [responseStatusCode_in] set to
    [null]. *)
let clear_response_status_code_in (t : t) : t =
  Input.clear "responseStatusCode_in" t

(** [clear_response_status_code_leq t] is [t] with [responseStatusCode_leq] set
    to [null]. *)
let clear_response_status_code_leq (t : t) : t =
  Input.clear "responseStatusCode_leq" t

(** [clear_response_status_code_lt t] is [t] with [responseStatusCode_lt] set to
    [null]. *)
let clear_response_status_code_lt (t : t) : t =
  Input.clear "responseStatusCode_lt" t

(** [clear_response_status_code_neq t] is [t] with [responseStatusCode_neq] set
    to [null]. *)
let clear_response_status_code_neq (t : t) : t =
  Input.clear "responseStatusCode_neq" t

(** [clear_response_status_code_notin t] is [t] with [responseStatusCode_notin]
    set to [null]. *)
let clear_response_status_code_notin (t : t) : t =
  Input.clear "responseStatusCode_notin" t

(** [clear_result t] is [t] with [result] set to [null]. *)
let clear_result (t : t) : t = Input.clear "result" t

(** [clear_result_geq t] is [t] with [result_geq] set to [null]. *)
let clear_result_geq (t : t) : t = Input.clear "result_geq" t

(** [clear_result_gt t] is [t] with [result_gt] set to [null]. *)
let clear_result_gt (t : t) : t = Input.clear "result_gt" t

(** [clear_result_ilike t] is [t] with [result_ilike] set to [null]. *)
let clear_result_ilike (t : t) : t = Input.clear "result_ilike" t

(** [clear_result_in t] is [t] with [result_in] set to [null]. *)
let clear_result_in (t : t) : t = Input.clear "result_in" t

(** [clear_result_leq t] is [t] with [result_leq] set to [null]. *)
let clear_result_leq (t : t) : t = Input.clear "result_leq" t

(** [clear_result_like t] is [t] with [result_like] set to [null]. *)
let clear_result_like (t : t) : t = Input.clear "result_like" t

(** [clear_result_lt t] is [t] with [result_lt] set to [null]. *)
let clear_result_lt (t : t) : t = Input.clear "result_lt" t

(** [clear_result_neq t] is [t] with [result_neq] set to [null]. *)
let clear_result_neq (t : t) : t = Input.clear "result_neq" t

(** [clear_result_notin t] is [t] with [result_notin] set to [null]. *)
let clear_result_notin (t : t) : t = Input.clear "result_notin" t

(** [clear_result_notlike t] is [t] with [result_notlike] set to [null]. *)
let clear_result_notlike (t : t) : t = Input.clear "result_notlike" t
