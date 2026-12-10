(** The input object [AccountWorkersInvocationsAdaptiveFilter_InputObject]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?cache_status ?cache_status_geq ?cache_status_gt
    ?cache_status_ilike ?cache_status_in ?cache_status_leq ?cache_status_like
    ?cache_status_lt ?cache_status_neq ?cache_status_notin ?cache_status_notlike
    ?colo_code ?colo_code_geq ?colo_code_gt ?colo_code_ilike ?colo_code_in
    ?colo_code_leq ?colo_code_like ?colo_code_lt ?colo_code_neq ?colo_code_notin
    ?colo_code_notlike ?date ?date_geq ?date_gt ?date_in ?date_leq ?date_lt
    ?date_neq ?date_notin ?datetime ?datetime_fifteen_minutes
    ?datetime_fifteen_minutes_geq ?datetime_fifteen_minutes_gt
    ?datetime_fifteen_minutes_in ?datetime_fifteen_minutes_leq
    ?datetime_fifteen_minutes_lt ?datetime_fifteen_minutes_neq
    ?datetime_fifteen_minutes_notin ?datetime_five_minutes
    ?datetime_five_minutes_geq ?datetime_five_minutes_gt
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
    ?datetime_neq ?datetime_notin ?dispatch_namespace_name
    ?dispatch_namespace_name_geq ?dispatch_namespace_name_gt
    ?dispatch_namespace_name_ilike ?dispatch_namespace_name_in
    ?dispatch_namespace_name_leq ?dispatch_namespace_name_like
    ?dispatch_namespace_name_lt ?dispatch_namespace_name_neq
    ?dispatch_namespace_name_notin ?dispatch_namespace_name_notlike
    ?environment_name ?environment_name_geq ?environment_name_gt
    ?environment_name_ilike ?environment_name_in ?environment_name_leq
    ?environment_name_like ?environment_name_lt ?environment_name_neq
    ?environment_name_notin ?environment_name_notlike ?event_type
    ?event_type_geq ?event_type_gt ?event_type_ilike ?event_type_in
    ?event_type_leq ?event_type_like ?event_type_lt ?event_type_neq
    ?event_type_notin ?event_type_notlike ?http_response_status
    ?http_response_status_geq ?http_response_status_gt ?http_response_status_in
    ?http_response_status_leq ?http_response_status_lt ?http_response_status_neq
    ?http_response_status_notin ?is_dispatcher ?is_dispatcher_geq
    ?is_dispatcher_gt ?is_dispatcher_in ?is_dispatcher_leq ?is_dispatcher_lt
    ?is_dispatcher_neq ?is_dispatcher_notin ?is_preview ?is_preview_geq
    ?is_preview_gt ?is_preview_in ?is_preview_leq ?is_preview_lt ?is_preview_neq
    ?is_preview_notin ?preview_slug ?preview_slug_geq ?preview_slug_gt
    ?preview_slug_ilike ?preview_slug_in ?preview_slug_leq ?preview_slug_like
    ?preview_slug_lt ?preview_slug_neq ?preview_slug_notin ?preview_slug_notlike
    ?script_name ?script_name_geq ?script_name_gt ?script_name_ilike
    ?script_name_in ?script_name_leq ?script_name_like ?script_name_lt
    ?script_name_neq ?script_name_notin ?script_name_notlike ?script_tag
    ?script_tag_geq ?script_tag_gt ?script_tag_ilike ?script_tag_in
    ?script_tag_leq ?script_tag_like ?script_tag_lt ?script_tag_neq
    ?script_tag_notin ?script_tag_notlike ?script_version ?script_version_geq
    ?script_version_gt ?script_version_ilike ?script_version_in
    ?script_version_leq ?script_version_like ?script_version_lt
    ?script_version_neq ?script_version_notin ?script_version_notlike ?status
    ?status_geq ?status_gt ?status_ilike ?status_in ?status_leq ?status_like
    ?status_lt ?status_neq ?status_notin ?status_notlike ?tags_has ?tags_hasall
    ?tags_hasany ?tags_isempty ?tags_nothas ?usage_model ?usage_model_geq
    ?usage_model_gt ?usage_model_ilike ?usage_model_in ?usage_model_leq
    ?usage_model_like ?usage_model_lt ?usage_model_neq ?usage_model_notin
    ?usage_model_notlike () : t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types.account_workers_invocations_adaptive_filter_input_object list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types.account_workers_invocations_adaptive_filter_input_object list
            option);
      Input.opt "cacheStatus" Jsont.string cache_status;
      Input.opt "cacheStatus_geq" Jsont.string cache_status_geq;
      Input.opt "cacheStatus_gt" Jsont.string cache_status_gt;
      Input.opt "cacheStatus_ilike" Jsont.string cache_status_ilike;
      Input.opt "cacheStatus_in" (Jsont.list Jsont.string) cache_status_in;
      Input.opt "cacheStatus_leq" Jsont.string cache_status_leq;
      Input.opt "cacheStatus_like" Jsont.string cache_status_like;
      Input.opt "cacheStatus_lt" Jsont.string cache_status_lt;
      Input.opt "cacheStatus_neq" Jsont.string cache_status_neq;
      Input.opt "cacheStatus_notin" (Jsont.list Jsont.string) cache_status_notin;
      Input.opt "cacheStatus_notlike" Jsont.string cache_status_notlike;
      Input.opt "coloCode" Jsont.string colo_code;
      Input.opt "coloCode_geq" Jsont.string colo_code_geq;
      Input.opt "coloCode_gt" Jsont.string colo_code_gt;
      Input.opt "coloCode_ilike" Jsont.string colo_code_ilike;
      Input.opt "coloCode_in" (Jsont.list Jsont.string) colo_code_in;
      Input.opt "coloCode_leq" Jsont.string colo_code_leq;
      Input.opt "coloCode_like" Jsont.string colo_code_like;
      Input.opt "coloCode_lt" Jsont.string colo_code_lt;
      Input.opt "coloCode_neq" Jsont.string colo_code_neq;
      Input.opt "coloCode_notin" (Jsont.list Jsont.string) colo_code_notin;
      Input.opt "coloCode_notlike" Jsont.string colo_code_notlike;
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
      Input.opt "dispatchNamespaceName" Jsont.string dispatch_namespace_name;
      Input.opt "dispatchNamespaceName_geq" Jsont.string
        dispatch_namespace_name_geq;
      Input.opt "dispatchNamespaceName_gt" Jsont.string
        dispatch_namespace_name_gt;
      Input.opt "dispatchNamespaceName_ilike" Jsont.string
        dispatch_namespace_name_ilike;
      Input.opt "dispatchNamespaceName_in" (Jsont.list Jsont.string)
        dispatch_namespace_name_in;
      Input.opt "dispatchNamespaceName_leq" Jsont.string
        dispatch_namespace_name_leq;
      Input.opt "dispatchNamespaceName_like" Jsont.string
        dispatch_namespace_name_like;
      Input.opt "dispatchNamespaceName_lt" Jsont.string
        dispatch_namespace_name_lt;
      Input.opt "dispatchNamespaceName_neq" Jsont.string
        dispatch_namespace_name_neq;
      Input.opt "dispatchNamespaceName_notin" (Jsont.list Jsont.string)
        dispatch_namespace_name_notin;
      Input.opt "dispatchNamespaceName_notlike" Jsont.string
        dispatch_namespace_name_notlike;
      Input.opt "environmentName" Jsont.string environment_name;
      Input.opt "environmentName_geq" Jsont.string environment_name_geq;
      Input.opt "environmentName_gt" Jsont.string environment_name_gt;
      Input.opt "environmentName_ilike" Jsont.string environment_name_ilike;
      Input.opt "environmentName_in" (Jsont.list Jsont.string)
        environment_name_in;
      Input.opt "environmentName_leq" Jsont.string environment_name_leq;
      Input.opt "environmentName_like" Jsont.string environment_name_like;
      Input.opt "environmentName_lt" Jsont.string environment_name_lt;
      Input.opt "environmentName_neq" Jsont.string environment_name_neq;
      Input.opt "environmentName_notin" (Jsont.list Jsont.string)
        environment_name_notin;
      Input.opt "environmentName_notlike" Jsont.string environment_name_notlike;
      Input.opt "eventType" Jsont.string event_type;
      Input.opt "eventType_geq" Jsont.string event_type_geq;
      Input.opt "eventType_gt" Jsont.string event_type_gt;
      Input.opt "eventType_ilike" Jsont.string event_type_ilike;
      Input.opt "eventType_in" (Jsont.list Jsont.string) event_type_in;
      Input.opt "eventType_leq" Jsont.string event_type_leq;
      Input.opt "eventType_like" Jsont.string event_type_like;
      Input.opt "eventType_lt" Jsont.string event_type_lt;
      Input.opt "eventType_neq" Jsont.string event_type_neq;
      Input.opt "eventType_notin" (Jsont.list Jsont.string) event_type_notin;
      Input.opt "eventType_notlike" Jsont.string event_type_notlike;
      Input.opt "httpResponseStatus" Jsont.int http_response_status;
      Input.opt "httpResponseStatus_geq" Jsont.int http_response_status_geq;
      Input.opt "httpResponseStatus_gt" Jsont.int http_response_status_gt;
      Input.opt "httpResponseStatus_in" (Jsont.list Jsont.int)
        http_response_status_in;
      Input.opt "httpResponseStatus_leq" Jsont.int http_response_status_leq;
      Input.opt "httpResponseStatus_lt" Jsont.int http_response_status_lt;
      Input.opt "httpResponseStatus_neq" Jsont.int http_response_status_neq;
      Input.opt "httpResponseStatus_notin" (Jsont.list Jsont.int)
        http_response_status_notin;
      Input.opt "isDispatcher" Jsont.int is_dispatcher;
      Input.opt "isDispatcher_geq" Jsont.int is_dispatcher_geq;
      Input.opt "isDispatcher_gt" Jsont.int is_dispatcher_gt;
      Input.opt "isDispatcher_in" Jsont.string is_dispatcher_in;
      Input.opt "isDispatcher_leq" Jsont.int is_dispatcher_leq;
      Input.opt "isDispatcher_lt" Jsont.int is_dispatcher_lt;
      Input.opt "isDispatcher_neq" Jsont.int is_dispatcher_neq;
      Input.opt "isDispatcher_notin" Jsont.string is_dispatcher_notin;
      Input.opt "isPreview" Jsont.int is_preview;
      Input.opt "isPreview_geq" Jsont.int is_preview_geq;
      Input.opt "isPreview_gt" Jsont.int is_preview_gt;
      Input.opt "isPreview_in" Jsont.string is_preview_in;
      Input.opt "isPreview_leq" Jsont.int is_preview_leq;
      Input.opt "isPreview_lt" Jsont.int is_preview_lt;
      Input.opt "isPreview_neq" Jsont.int is_preview_neq;
      Input.opt "isPreview_notin" Jsont.string is_preview_notin;
      Input.opt "previewSlug" Jsont.string preview_slug;
      Input.opt "previewSlug_geq" Jsont.string preview_slug_geq;
      Input.opt "previewSlug_gt" Jsont.string preview_slug_gt;
      Input.opt "previewSlug_ilike" Jsont.string preview_slug_ilike;
      Input.opt "previewSlug_in" (Jsont.list Jsont.string) preview_slug_in;
      Input.opt "previewSlug_leq" Jsont.string preview_slug_leq;
      Input.opt "previewSlug_like" Jsont.string preview_slug_like;
      Input.opt "previewSlug_lt" Jsont.string preview_slug_lt;
      Input.opt "previewSlug_neq" Jsont.string preview_slug_neq;
      Input.opt "previewSlug_notin" (Jsont.list Jsont.string) preview_slug_notin;
      Input.opt "previewSlug_notlike" Jsont.string preview_slug_notlike;
      Input.opt "scriptName" Jsont.string script_name;
      Input.opt "scriptName_geq" Jsont.string script_name_geq;
      Input.opt "scriptName_gt" Jsont.string script_name_gt;
      Input.opt "scriptName_ilike" Jsont.string script_name_ilike;
      Input.opt "scriptName_in" (Jsont.list Jsont.string) script_name_in;
      Input.opt "scriptName_leq" Jsont.string script_name_leq;
      Input.opt "scriptName_like" Jsont.string script_name_like;
      Input.opt "scriptName_lt" Jsont.string script_name_lt;
      Input.opt "scriptName_neq" Jsont.string script_name_neq;
      Input.opt "scriptName_notin" (Jsont.list Jsont.string) script_name_notin;
      Input.opt "scriptName_notlike" Jsont.string script_name_notlike;
      Input.opt "scriptTag" Jsont.string script_tag;
      Input.opt "scriptTag_geq" Jsont.string script_tag_geq;
      Input.opt "scriptTag_gt" Jsont.string script_tag_gt;
      Input.opt "scriptTag_ilike" Jsont.string script_tag_ilike;
      Input.opt "scriptTag_in" (Jsont.list Jsont.string) script_tag_in;
      Input.opt "scriptTag_leq" Jsont.string script_tag_leq;
      Input.opt "scriptTag_like" Jsont.string script_tag_like;
      Input.opt "scriptTag_lt" Jsont.string script_tag_lt;
      Input.opt "scriptTag_neq" Jsont.string script_tag_neq;
      Input.opt "scriptTag_notin" (Jsont.list Jsont.string) script_tag_notin;
      Input.opt "scriptTag_notlike" Jsont.string script_tag_notlike;
      Input.opt "scriptVersion" Jsont.string script_version;
      Input.opt "scriptVersion_geq" Jsont.string script_version_geq;
      Input.opt "scriptVersion_gt" Jsont.string script_version_gt;
      Input.opt "scriptVersion_ilike" Jsont.string script_version_ilike;
      Input.opt "scriptVersion_in" (Jsont.list Jsont.string) script_version_in;
      Input.opt "scriptVersion_leq" Jsont.string script_version_leq;
      Input.opt "scriptVersion_like" Jsont.string script_version_like;
      Input.opt "scriptVersion_lt" Jsont.string script_version_lt;
      Input.opt "scriptVersion_neq" Jsont.string script_version_neq;
      Input.opt "scriptVersion_notin" (Jsont.list Jsont.string)
        script_version_notin;
      Input.opt "scriptVersion_notlike" Jsont.string script_version_notlike;
      Input.opt "status" Jsont.string status;
      Input.opt "status_geq" Jsont.string status_geq;
      Input.opt "status_gt" Jsont.string status_gt;
      Input.opt "status_ilike" Jsont.string status_ilike;
      Input.opt "status_in" (Jsont.list Jsont.string) status_in;
      Input.opt "status_leq" Jsont.string status_leq;
      Input.opt "status_like" Jsont.string status_like;
      Input.opt "status_lt" Jsont.string status_lt;
      Input.opt "status_neq" Jsont.string status_neq;
      Input.opt "status_notin" (Jsont.list Jsont.string) status_notin;
      Input.opt "status_notlike" Jsont.string status_notlike;
      Input.opt "tags_has" Jsont.string tags_has;
      Input.opt "tags_hasall" (Jsont.list Jsont.string) tags_hasall;
      Input.opt "tags_hasany" (Jsont.list Jsont.string) tags_hasany;
      Input.opt "tags_isempty" Jsont.bool tags_isempty;
      Input.opt "tags_nothas" Jsont.string tags_nothas;
      Input.opt "usageModel" Jsont.string usage_model;
      Input.opt "usageModel_geq" Jsont.string usage_model_geq;
      Input.opt "usageModel_gt" Jsont.string usage_model_gt;
      Input.opt "usageModel_ilike" Jsont.string usage_model_ilike;
      Input.opt "usageModel_in" (Jsont.list Jsont.string) usage_model_in;
      Input.opt "usageModel_leq" Jsont.string usage_model_leq;
      Input.opt "usageModel_like" Jsont.string usage_model_like;
      Input.opt "usageModel_lt" Jsont.string usage_model_lt;
      Input.opt "usageModel_neq" Jsont.string usage_model_neq;
      Input.opt "usageModel_notin" (Jsont.list Jsont.string) usage_model_notin;
      Input.opt "usageModel_notlike" Jsont.string usage_model_notlike;
    ]

(** [clear_and_ t] is [t] with [AND] set to [null]. *)
let clear_and_ (t : t) : t = Input.clear "AND" t

(** [clear_or_ t] is [t] with [OR] set to [null]. *)
let clear_or_ (t : t) : t = Input.clear "OR" t

(** [clear_cache_status t] is [t] with [cacheStatus] set to [null]. *)
let clear_cache_status (t : t) : t = Input.clear "cacheStatus" t

(** [clear_cache_status_geq t] is [t] with [cacheStatus_geq] set to [null]. *)
let clear_cache_status_geq (t : t) : t = Input.clear "cacheStatus_geq" t

(** [clear_cache_status_gt t] is [t] with [cacheStatus_gt] set to [null]. *)
let clear_cache_status_gt (t : t) : t = Input.clear "cacheStatus_gt" t

(** [clear_cache_status_ilike t] is [t] with [cacheStatus_ilike] set to [null].
*)
let clear_cache_status_ilike (t : t) : t = Input.clear "cacheStatus_ilike" t

(** [clear_cache_status_in t] is [t] with [cacheStatus_in] set to [null]. *)
let clear_cache_status_in (t : t) : t = Input.clear "cacheStatus_in" t

(** [clear_cache_status_leq t] is [t] with [cacheStatus_leq] set to [null]. *)
let clear_cache_status_leq (t : t) : t = Input.clear "cacheStatus_leq" t

(** [clear_cache_status_like t] is [t] with [cacheStatus_like] set to [null]. *)
let clear_cache_status_like (t : t) : t = Input.clear "cacheStatus_like" t

(** [clear_cache_status_lt t] is [t] with [cacheStatus_lt] set to [null]. *)
let clear_cache_status_lt (t : t) : t = Input.clear "cacheStatus_lt" t

(** [clear_cache_status_neq t] is [t] with [cacheStatus_neq] set to [null]. *)
let clear_cache_status_neq (t : t) : t = Input.clear "cacheStatus_neq" t

(** [clear_cache_status_notin t] is [t] with [cacheStatus_notin] set to [null].
*)
let clear_cache_status_notin (t : t) : t = Input.clear "cacheStatus_notin" t

(** [clear_cache_status_notlike t] is [t] with [cacheStatus_notlike] set to
    [null]. *)
let clear_cache_status_notlike (t : t) : t = Input.clear "cacheStatus_notlike" t

(** [clear_colo_code t] is [t] with [coloCode] set to [null]. *)
let clear_colo_code (t : t) : t = Input.clear "coloCode" t

(** [clear_colo_code_geq t] is [t] with [coloCode_geq] set to [null]. *)
let clear_colo_code_geq (t : t) : t = Input.clear "coloCode_geq" t

(** [clear_colo_code_gt t] is [t] with [coloCode_gt] set to [null]. *)
let clear_colo_code_gt (t : t) : t = Input.clear "coloCode_gt" t

(** [clear_colo_code_ilike t] is [t] with [coloCode_ilike] set to [null]. *)
let clear_colo_code_ilike (t : t) : t = Input.clear "coloCode_ilike" t

(** [clear_colo_code_in t] is [t] with [coloCode_in] set to [null]. *)
let clear_colo_code_in (t : t) : t = Input.clear "coloCode_in" t

(** [clear_colo_code_leq t] is [t] with [coloCode_leq] set to [null]. *)
let clear_colo_code_leq (t : t) : t = Input.clear "coloCode_leq" t

(** [clear_colo_code_like t] is [t] with [coloCode_like] set to [null]. *)
let clear_colo_code_like (t : t) : t = Input.clear "coloCode_like" t

(** [clear_colo_code_lt t] is [t] with [coloCode_lt] set to [null]. *)
let clear_colo_code_lt (t : t) : t = Input.clear "coloCode_lt" t

(** [clear_colo_code_neq t] is [t] with [coloCode_neq] set to [null]. *)
let clear_colo_code_neq (t : t) : t = Input.clear "coloCode_neq" t

(** [clear_colo_code_notin t] is [t] with [coloCode_notin] set to [null]. *)
let clear_colo_code_notin (t : t) : t = Input.clear "coloCode_notin" t

(** [clear_colo_code_notlike t] is [t] with [coloCode_notlike] set to [null]. *)
let clear_colo_code_notlike (t : t) : t = Input.clear "coloCode_notlike" t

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

(** [clear_dispatch_namespace_name t] is [t] with [dispatchNamespaceName] set to
    [null]. *)
let clear_dispatch_namespace_name (t : t) : t =
  Input.clear "dispatchNamespaceName" t

(** [clear_dispatch_namespace_name_geq t] is [t] with
    [dispatchNamespaceName_geq] set to [null]. *)
let clear_dispatch_namespace_name_geq (t : t) : t =
  Input.clear "dispatchNamespaceName_geq" t

(** [clear_dispatch_namespace_name_gt t] is [t] with [dispatchNamespaceName_gt]
    set to [null]. *)
let clear_dispatch_namespace_name_gt (t : t) : t =
  Input.clear "dispatchNamespaceName_gt" t

(** [clear_dispatch_namespace_name_ilike t] is [t] with
    [dispatchNamespaceName_ilike] set to [null]. *)
let clear_dispatch_namespace_name_ilike (t : t) : t =
  Input.clear "dispatchNamespaceName_ilike" t

(** [clear_dispatch_namespace_name_in t] is [t] with [dispatchNamespaceName_in]
    set to [null]. *)
let clear_dispatch_namespace_name_in (t : t) : t =
  Input.clear "dispatchNamespaceName_in" t

(** [clear_dispatch_namespace_name_leq t] is [t] with
    [dispatchNamespaceName_leq] set to [null]. *)
let clear_dispatch_namespace_name_leq (t : t) : t =
  Input.clear "dispatchNamespaceName_leq" t

(** [clear_dispatch_namespace_name_like t] is [t] with
    [dispatchNamespaceName_like] set to [null]. *)
let clear_dispatch_namespace_name_like (t : t) : t =
  Input.clear "dispatchNamespaceName_like" t

(** [clear_dispatch_namespace_name_lt t] is [t] with [dispatchNamespaceName_lt]
    set to [null]. *)
let clear_dispatch_namespace_name_lt (t : t) : t =
  Input.clear "dispatchNamespaceName_lt" t

(** [clear_dispatch_namespace_name_neq t] is [t] with
    [dispatchNamespaceName_neq] set to [null]. *)
let clear_dispatch_namespace_name_neq (t : t) : t =
  Input.clear "dispatchNamespaceName_neq" t

(** [clear_dispatch_namespace_name_notin t] is [t] with
    [dispatchNamespaceName_notin] set to [null]. *)
let clear_dispatch_namespace_name_notin (t : t) : t =
  Input.clear "dispatchNamespaceName_notin" t

(** [clear_dispatch_namespace_name_notlike t] is [t] with
    [dispatchNamespaceName_notlike] set to [null]. *)
let clear_dispatch_namespace_name_notlike (t : t) : t =
  Input.clear "dispatchNamespaceName_notlike" t

(** [clear_environment_name t] is [t] with [environmentName] set to [null]. *)
let clear_environment_name (t : t) : t = Input.clear "environmentName" t

(** [clear_environment_name_geq t] is [t] with [environmentName_geq] set to
    [null]. *)
let clear_environment_name_geq (t : t) : t = Input.clear "environmentName_geq" t

(** [clear_environment_name_gt t] is [t] with [environmentName_gt] set to
    [null]. *)
let clear_environment_name_gt (t : t) : t = Input.clear "environmentName_gt" t

(** [clear_environment_name_ilike t] is [t] with [environmentName_ilike] set to
    [null]. *)
let clear_environment_name_ilike (t : t) : t =
  Input.clear "environmentName_ilike" t

(** [clear_environment_name_in t] is [t] with [environmentName_in] set to
    [null]. *)
let clear_environment_name_in (t : t) : t = Input.clear "environmentName_in" t

(** [clear_environment_name_leq t] is [t] with [environmentName_leq] set to
    [null]. *)
let clear_environment_name_leq (t : t) : t = Input.clear "environmentName_leq" t

(** [clear_environment_name_like t] is [t] with [environmentName_like] set to
    [null]. *)
let clear_environment_name_like (t : t) : t =
  Input.clear "environmentName_like" t

(** [clear_environment_name_lt t] is [t] with [environmentName_lt] set to
    [null]. *)
let clear_environment_name_lt (t : t) : t = Input.clear "environmentName_lt" t

(** [clear_environment_name_neq t] is [t] with [environmentName_neq] set to
    [null]. *)
let clear_environment_name_neq (t : t) : t = Input.clear "environmentName_neq" t

(** [clear_environment_name_notin t] is [t] with [environmentName_notin] set to
    [null]. *)
let clear_environment_name_notin (t : t) : t =
  Input.clear "environmentName_notin" t

(** [clear_environment_name_notlike t] is [t] with [environmentName_notlike] set
    to [null]. *)
let clear_environment_name_notlike (t : t) : t =
  Input.clear "environmentName_notlike" t

(** [clear_event_type t] is [t] with [eventType] set to [null]. *)
let clear_event_type (t : t) : t = Input.clear "eventType" t

(** [clear_event_type_geq t] is [t] with [eventType_geq] set to [null]. *)
let clear_event_type_geq (t : t) : t = Input.clear "eventType_geq" t

(** [clear_event_type_gt t] is [t] with [eventType_gt] set to [null]. *)
let clear_event_type_gt (t : t) : t = Input.clear "eventType_gt" t

(** [clear_event_type_ilike t] is [t] with [eventType_ilike] set to [null]. *)
let clear_event_type_ilike (t : t) : t = Input.clear "eventType_ilike" t

(** [clear_event_type_in t] is [t] with [eventType_in] set to [null]. *)
let clear_event_type_in (t : t) : t = Input.clear "eventType_in" t

(** [clear_event_type_leq t] is [t] with [eventType_leq] set to [null]. *)
let clear_event_type_leq (t : t) : t = Input.clear "eventType_leq" t

(** [clear_event_type_like t] is [t] with [eventType_like] set to [null]. *)
let clear_event_type_like (t : t) : t = Input.clear "eventType_like" t

(** [clear_event_type_lt t] is [t] with [eventType_lt] set to [null]. *)
let clear_event_type_lt (t : t) : t = Input.clear "eventType_lt" t

(** [clear_event_type_neq t] is [t] with [eventType_neq] set to [null]. *)
let clear_event_type_neq (t : t) : t = Input.clear "eventType_neq" t

(** [clear_event_type_notin t] is [t] with [eventType_notin] set to [null]. *)
let clear_event_type_notin (t : t) : t = Input.clear "eventType_notin" t

(** [clear_event_type_notlike t] is [t] with [eventType_notlike] set to [null].
*)
let clear_event_type_notlike (t : t) : t = Input.clear "eventType_notlike" t

(** [clear_http_response_status t] is [t] with [httpResponseStatus] set to
    [null]. *)
let clear_http_response_status (t : t) : t = Input.clear "httpResponseStatus" t

(** [clear_http_response_status_geq t] is [t] with [httpResponseStatus_geq] set
    to [null]. *)
let clear_http_response_status_geq (t : t) : t =
  Input.clear "httpResponseStatus_geq" t

(** [clear_http_response_status_gt t] is [t] with [httpResponseStatus_gt] set to
    [null]. *)
let clear_http_response_status_gt (t : t) : t =
  Input.clear "httpResponseStatus_gt" t

(** [clear_http_response_status_in t] is [t] with [httpResponseStatus_in] set to
    [null]. *)
let clear_http_response_status_in (t : t) : t =
  Input.clear "httpResponseStatus_in" t

(** [clear_http_response_status_leq t] is [t] with [httpResponseStatus_leq] set
    to [null]. *)
let clear_http_response_status_leq (t : t) : t =
  Input.clear "httpResponseStatus_leq" t

(** [clear_http_response_status_lt t] is [t] with [httpResponseStatus_lt] set to
    [null]. *)
let clear_http_response_status_lt (t : t) : t =
  Input.clear "httpResponseStatus_lt" t

(** [clear_http_response_status_neq t] is [t] with [httpResponseStatus_neq] set
    to [null]. *)
let clear_http_response_status_neq (t : t) : t =
  Input.clear "httpResponseStatus_neq" t

(** [clear_http_response_status_notin t] is [t] with [httpResponseStatus_notin]
    set to [null]. *)
let clear_http_response_status_notin (t : t) : t =
  Input.clear "httpResponseStatus_notin" t

(** [clear_is_dispatcher t] is [t] with [isDispatcher] set to [null]. *)
let clear_is_dispatcher (t : t) : t = Input.clear "isDispatcher" t

(** [clear_is_dispatcher_geq t] is [t] with [isDispatcher_geq] set to [null]. *)
let clear_is_dispatcher_geq (t : t) : t = Input.clear "isDispatcher_geq" t

(** [clear_is_dispatcher_gt t] is [t] with [isDispatcher_gt] set to [null]. *)
let clear_is_dispatcher_gt (t : t) : t = Input.clear "isDispatcher_gt" t

(** [clear_is_dispatcher_in t] is [t] with [isDispatcher_in] set to [null]. *)
let clear_is_dispatcher_in (t : t) : t = Input.clear "isDispatcher_in" t

(** [clear_is_dispatcher_leq t] is [t] with [isDispatcher_leq] set to [null]. *)
let clear_is_dispatcher_leq (t : t) : t = Input.clear "isDispatcher_leq" t

(** [clear_is_dispatcher_lt t] is [t] with [isDispatcher_lt] set to [null]. *)
let clear_is_dispatcher_lt (t : t) : t = Input.clear "isDispatcher_lt" t

(** [clear_is_dispatcher_neq t] is [t] with [isDispatcher_neq] set to [null]. *)
let clear_is_dispatcher_neq (t : t) : t = Input.clear "isDispatcher_neq" t

(** [clear_is_dispatcher_notin t] is [t] with [isDispatcher_notin] set to
    [null]. *)
let clear_is_dispatcher_notin (t : t) : t = Input.clear "isDispatcher_notin" t

(** [clear_is_preview t] is [t] with [isPreview] set to [null]. *)
let clear_is_preview (t : t) : t = Input.clear "isPreview" t

(** [clear_is_preview_geq t] is [t] with [isPreview_geq] set to [null]. *)
let clear_is_preview_geq (t : t) : t = Input.clear "isPreview_geq" t

(** [clear_is_preview_gt t] is [t] with [isPreview_gt] set to [null]. *)
let clear_is_preview_gt (t : t) : t = Input.clear "isPreview_gt" t

(** [clear_is_preview_in t] is [t] with [isPreview_in] set to [null]. *)
let clear_is_preview_in (t : t) : t = Input.clear "isPreview_in" t

(** [clear_is_preview_leq t] is [t] with [isPreview_leq] set to [null]. *)
let clear_is_preview_leq (t : t) : t = Input.clear "isPreview_leq" t

(** [clear_is_preview_lt t] is [t] with [isPreview_lt] set to [null]. *)
let clear_is_preview_lt (t : t) : t = Input.clear "isPreview_lt" t

(** [clear_is_preview_neq t] is [t] with [isPreview_neq] set to [null]. *)
let clear_is_preview_neq (t : t) : t = Input.clear "isPreview_neq" t

(** [clear_is_preview_notin t] is [t] with [isPreview_notin] set to [null]. *)
let clear_is_preview_notin (t : t) : t = Input.clear "isPreview_notin" t

(** [clear_preview_slug t] is [t] with [previewSlug] set to [null]. *)
let clear_preview_slug (t : t) : t = Input.clear "previewSlug" t

(** [clear_preview_slug_geq t] is [t] with [previewSlug_geq] set to [null]. *)
let clear_preview_slug_geq (t : t) : t = Input.clear "previewSlug_geq" t

(** [clear_preview_slug_gt t] is [t] with [previewSlug_gt] set to [null]. *)
let clear_preview_slug_gt (t : t) : t = Input.clear "previewSlug_gt" t

(** [clear_preview_slug_ilike t] is [t] with [previewSlug_ilike] set to [null].
*)
let clear_preview_slug_ilike (t : t) : t = Input.clear "previewSlug_ilike" t

(** [clear_preview_slug_in t] is [t] with [previewSlug_in] set to [null]. *)
let clear_preview_slug_in (t : t) : t = Input.clear "previewSlug_in" t

(** [clear_preview_slug_leq t] is [t] with [previewSlug_leq] set to [null]. *)
let clear_preview_slug_leq (t : t) : t = Input.clear "previewSlug_leq" t

(** [clear_preview_slug_like t] is [t] with [previewSlug_like] set to [null]. *)
let clear_preview_slug_like (t : t) : t = Input.clear "previewSlug_like" t

(** [clear_preview_slug_lt t] is [t] with [previewSlug_lt] set to [null]. *)
let clear_preview_slug_lt (t : t) : t = Input.clear "previewSlug_lt" t

(** [clear_preview_slug_neq t] is [t] with [previewSlug_neq] set to [null]. *)
let clear_preview_slug_neq (t : t) : t = Input.clear "previewSlug_neq" t

(** [clear_preview_slug_notin t] is [t] with [previewSlug_notin] set to [null].
*)
let clear_preview_slug_notin (t : t) : t = Input.clear "previewSlug_notin" t

(** [clear_preview_slug_notlike t] is [t] with [previewSlug_notlike] set to
    [null]. *)
let clear_preview_slug_notlike (t : t) : t = Input.clear "previewSlug_notlike" t

(** [clear_script_name t] is [t] with [scriptName] set to [null]. *)
let clear_script_name (t : t) : t = Input.clear "scriptName" t

(** [clear_script_name_geq t] is [t] with [scriptName_geq] set to [null]. *)
let clear_script_name_geq (t : t) : t = Input.clear "scriptName_geq" t

(** [clear_script_name_gt t] is [t] with [scriptName_gt] set to [null]. *)
let clear_script_name_gt (t : t) : t = Input.clear "scriptName_gt" t

(** [clear_script_name_ilike t] is [t] with [scriptName_ilike] set to [null]. *)
let clear_script_name_ilike (t : t) : t = Input.clear "scriptName_ilike" t

(** [clear_script_name_in t] is [t] with [scriptName_in] set to [null]. *)
let clear_script_name_in (t : t) : t = Input.clear "scriptName_in" t

(** [clear_script_name_leq t] is [t] with [scriptName_leq] set to [null]. *)
let clear_script_name_leq (t : t) : t = Input.clear "scriptName_leq" t

(** [clear_script_name_like t] is [t] with [scriptName_like] set to [null]. *)
let clear_script_name_like (t : t) : t = Input.clear "scriptName_like" t

(** [clear_script_name_lt t] is [t] with [scriptName_lt] set to [null]. *)
let clear_script_name_lt (t : t) : t = Input.clear "scriptName_lt" t

(** [clear_script_name_neq t] is [t] with [scriptName_neq] set to [null]. *)
let clear_script_name_neq (t : t) : t = Input.clear "scriptName_neq" t

(** [clear_script_name_notin t] is [t] with [scriptName_notin] set to [null]. *)
let clear_script_name_notin (t : t) : t = Input.clear "scriptName_notin" t

(** [clear_script_name_notlike t] is [t] with [scriptName_notlike] set to
    [null]. *)
let clear_script_name_notlike (t : t) : t = Input.clear "scriptName_notlike" t

(** [clear_script_tag t] is [t] with [scriptTag] set to [null]. *)
let clear_script_tag (t : t) : t = Input.clear "scriptTag" t

(** [clear_script_tag_geq t] is [t] with [scriptTag_geq] set to [null]. *)
let clear_script_tag_geq (t : t) : t = Input.clear "scriptTag_geq" t

(** [clear_script_tag_gt t] is [t] with [scriptTag_gt] set to [null]. *)
let clear_script_tag_gt (t : t) : t = Input.clear "scriptTag_gt" t

(** [clear_script_tag_ilike t] is [t] with [scriptTag_ilike] set to [null]. *)
let clear_script_tag_ilike (t : t) : t = Input.clear "scriptTag_ilike" t

(** [clear_script_tag_in t] is [t] with [scriptTag_in] set to [null]. *)
let clear_script_tag_in (t : t) : t = Input.clear "scriptTag_in" t

(** [clear_script_tag_leq t] is [t] with [scriptTag_leq] set to [null]. *)
let clear_script_tag_leq (t : t) : t = Input.clear "scriptTag_leq" t

(** [clear_script_tag_like t] is [t] with [scriptTag_like] set to [null]. *)
let clear_script_tag_like (t : t) : t = Input.clear "scriptTag_like" t

(** [clear_script_tag_lt t] is [t] with [scriptTag_lt] set to [null]. *)
let clear_script_tag_lt (t : t) : t = Input.clear "scriptTag_lt" t

(** [clear_script_tag_neq t] is [t] with [scriptTag_neq] set to [null]. *)
let clear_script_tag_neq (t : t) : t = Input.clear "scriptTag_neq" t

(** [clear_script_tag_notin t] is [t] with [scriptTag_notin] set to [null]. *)
let clear_script_tag_notin (t : t) : t = Input.clear "scriptTag_notin" t

(** [clear_script_tag_notlike t] is [t] with [scriptTag_notlike] set to [null].
*)
let clear_script_tag_notlike (t : t) : t = Input.clear "scriptTag_notlike" t

(** [clear_script_version t] is [t] with [scriptVersion] set to [null]. *)
let clear_script_version (t : t) : t = Input.clear "scriptVersion" t

(** [clear_script_version_geq t] is [t] with [scriptVersion_geq] set to [null].
*)
let clear_script_version_geq (t : t) : t = Input.clear "scriptVersion_geq" t

(** [clear_script_version_gt t] is [t] with [scriptVersion_gt] set to [null]. *)
let clear_script_version_gt (t : t) : t = Input.clear "scriptVersion_gt" t

(** [clear_script_version_ilike t] is [t] with [scriptVersion_ilike] set to
    [null]. *)
let clear_script_version_ilike (t : t) : t = Input.clear "scriptVersion_ilike" t

(** [clear_script_version_in t] is [t] with [scriptVersion_in] set to [null]. *)
let clear_script_version_in (t : t) : t = Input.clear "scriptVersion_in" t

(** [clear_script_version_leq t] is [t] with [scriptVersion_leq] set to [null].
*)
let clear_script_version_leq (t : t) : t = Input.clear "scriptVersion_leq" t

(** [clear_script_version_like t] is [t] with [scriptVersion_like] set to
    [null]. *)
let clear_script_version_like (t : t) : t = Input.clear "scriptVersion_like" t

(** [clear_script_version_lt t] is [t] with [scriptVersion_lt] set to [null]. *)
let clear_script_version_lt (t : t) : t = Input.clear "scriptVersion_lt" t

(** [clear_script_version_neq t] is [t] with [scriptVersion_neq] set to [null].
*)
let clear_script_version_neq (t : t) : t = Input.clear "scriptVersion_neq" t

(** [clear_script_version_notin t] is [t] with [scriptVersion_notin] set to
    [null]. *)
let clear_script_version_notin (t : t) : t = Input.clear "scriptVersion_notin" t

(** [clear_script_version_notlike t] is [t] with [scriptVersion_notlike] set to
    [null]. *)
let clear_script_version_notlike (t : t) : t =
  Input.clear "scriptVersion_notlike" t

(** [clear_status t] is [t] with [status] set to [null]. *)
let clear_status (t : t) : t = Input.clear "status" t

(** [clear_status_geq t] is [t] with [status_geq] set to [null]. *)
let clear_status_geq (t : t) : t = Input.clear "status_geq" t

(** [clear_status_gt t] is [t] with [status_gt] set to [null]. *)
let clear_status_gt (t : t) : t = Input.clear "status_gt" t

(** [clear_status_ilike t] is [t] with [status_ilike] set to [null]. *)
let clear_status_ilike (t : t) : t = Input.clear "status_ilike" t

(** [clear_status_in t] is [t] with [status_in] set to [null]. *)
let clear_status_in (t : t) : t = Input.clear "status_in" t

(** [clear_status_leq t] is [t] with [status_leq] set to [null]. *)
let clear_status_leq (t : t) : t = Input.clear "status_leq" t

(** [clear_status_like t] is [t] with [status_like] set to [null]. *)
let clear_status_like (t : t) : t = Input.clear "status_like" t

(** [clear_status_lt t] is [t] with [status_lt] set to [null]. *)
let clear_status_lt (t : t) : t = Input.clear "status_lt" t

(** [clear_status_neq t] is [t] with [status_neq] set to [null]. *)
let clear_status_neq (t : t) : t = Input.clear "status_neq" t

(** [clear_status_notin t] is [t] with [status_notin] set to [null]. *)
let clear_status_notin (t : t) : t = Input.clear "status_notin" t

(** [clear_status_notlike t] is [t] with [status_notlike] set to [null]. *)
let clear_status_notlike (t : t) : t = Input.clear "status_notlike" t

(** [clear_tags_has t] is [t] with [tags_has] set to [null]. *)
let clear_tags_has (t : t) : t = Input.clear "tags_has" t

(** [clear_tags_hasall t] is [t] with [tags_hasall] set to [null]. *)
let clear_tags_hasall (t : t) : t = Input.clear "tags_hasall" t

(** [clear_tags_hasany t] is [t] with [tags_hasany] set to [null]. *)
let clear_tags_hasany (t : t) : t = Input.clear "tags_hasany" t

(** [clear_tags_isempty t] is [t] with [tags_isempty] set to [null]. *)
let clear_tags_isempty (t : t) : t = Input.clear "tags_isempty" t

(** [clear_tags_nothas t] is [t] with [tags_nothas] set to [null]. *)
let clear_tags_nothas (t : t) : t = Input.clear "tags_nothas" t

(** [clear_usage_model t] is [t] with [usageModel] set to [null]. *)
let clear_usage_model (t : t) : t = Input.clear "usageModel" t

(** [clear_usage_model_geq t] is [t] with [usageModel_geq] set to [null]. *)
let clear_usage_model_geq (t : t) : t = Input.clear "usageModel_geq" t

(** [clear_usage_model_gt t] is [t] with [usageModel_gt] set to [null]. *)
let clear_usage_model_gt (t : t) : t = Input.clear "usageModel_gt" t

(** [clear_usage_model_ilike t] is [t] with [usageModel_ilike] set to [null]. *)
let clear_usage_model_ilike (t : t) : t = Input.clear "usageModel_ilike" t

(** [clear_usage_model_in t] is [t] with [usageModel_in] set to [null]. *)
let clear_usage_model_in (t : t) : t = Input.clear "usageModel_in" t

(** [clear_usage_model_leq t] is [t] with [usageModel_leq] set to [null]. *)
let clear_usage_model_leq (t : t) : t = Input.clear "usageModel_leq" t

(** [clear_usage_model_like t] is [t] with [usageModel_like] set to [null]. *)
let clear_usage_model_like (t : t) : t = Input.clear "usageModel_like" t

(** [clear_usage_model_lt t] is [t] with [usageModel_lt] set to [null]. *)
let clear_usage_model_lt (t : t) : t = Input.clear "usageModel_lt" t

(** [clear_usage_model_neq t] is [t] with [usageModel_neq] set to [null]. *)
let clear_usage_model_neq (t : t) : t = Input.clear "usageModel_neq" t

(** [clear_usage_model_notin t] is [t] with [usageModel_notin] set to [null]. *)
let clear_usage_model_notin (t : t) : t = Input.clear "usageModel_notin" t

(** [clear_usage_model_notlike t] is [t] with [usageModel_notlike] set to
    [null]. *)
let clear_usage_model_notlike (t : t) : t = Input.clear "usageModel_notlike" t
