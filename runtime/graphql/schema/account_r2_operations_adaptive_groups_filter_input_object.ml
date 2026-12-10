(** The input object [AccountR2OperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?action_status ?action_status_geq ?action_status_gt
    ?action_status_ilike ?action_status_in ?action_status_leq
    ?action_status_like ?action_status_lt ?action_status_neq
    ?action_status_notin ?action_status_notlike ?action_type ?action_type_geq
    ?action_type_gt ?action_type_ilike ?action_type_in ?action_type_leq
    ?action_type_like ?action_type_lt ?action_type_neq ?action_type_notin
    ?action_type_notlike ?bucket_name ?bucket_name_geq ?bucket_name_gt
    ?bucket_name_ilike ?bucket_name_in ?bucket_name_leq ?bucket_name_like
    ?bucket_name_lt ?bucket_name_neq ?bucket_name_notin ?bucket_name_notlike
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
    ?datetime_lt ?datetime_neq ?datetime_notin ?eyeball_region
    ?eyeball_region_geq ?eyeball_region_gt ?eyeball_region_ilike
    ?eyeball_region_in ?eyeball_region_leq ?eyeball_region_like
    ?eyeball_region_lt ?eyeball_region_neq ?eyeball_region_notin
    ?eyeball_region_notlike ?object_name ?object_name_geq ?object_name_gt
    ?object_name_ilike ?object_name_in ?object_name_leq ?object_name_like
    ?object_name_lt ?object_name_neq ?object_name_notin ?object_name_notlike
    ?response_status_code ?response_status_code_geq ?response_status_code_gt
    ?response_status_code_in ?response_status_code_leq ?response_status_code_lt
    ?response_status_code_neq ?response_status_code_notin ?storage_class
    ?storage_class_geq ?storage_class_gt ?storage_class_ilike ?storage_class_in
    ?storage_class_leq ?storage_class_like ?storage_class_lt ?storage_class_neq
    ?storage_class_notin ?storage_class_notlike ?tags_has ?tags_hasall
    ?tags_hasany ?tags_isempty ?tags_nothas () : t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types.account_r2_operations_adaptive_groups_filter_input_object list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types.account_r2_operations_adaptive_groups_filter_input_object list
            option);
      Input.opt "actionStatus" Jsont.string action_status;
      Input.opt "actionStatus_geq" Jsont.string action_status_geq;
      Input.opt "actionStatus_gt" Jsont.string action_status_gt;
      Input.opt "actionStatus_ilike" Jsont.string action_status_ilike;
      Input.opt "actionStatus_in" (Jsont.list Jsont.string) action_status_in;
      Input.opt "actionStatus_leq" Jsont.string action_status_leq;
      Input.opt "actionStatus_like" Jsont.string action_status_like;
      Input.opt "actionStatus_lt" Jsont.string action_status_lt;
      Input.opt "actionStatus_neq" Jsont.string action_status_neq;
      Input.opt "actionStatus_notin" (Jsont.list Jsont.string)
        action_status_notin;
      Input.opt "actionStatus_notlike" Jsont.string action_status_notlike;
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
      Input.opt "bucketName" Jsont.string bucket_name;
      Input.opt "bucketName_geq" Jsont.string bucket_name_geq;
      Input.opt "bucketName_gt" Jsont.string bucket_name_gt;
      Input.opt "bucketName_ilike" Jsont.string bucket_name_ilike;
      Input.opt "bucketName_in" (Jsont.list Jsont.string) bucket_name_in;
      Input.opt "bucketName_leq" Jsont.string bucket_name_leq;
      Input.opt "bucketName_like" Jsont.string bucket_name_like;
      Input.opt "bucketName_lt" Jsont.string bucket_name_lt;
      Input.opt "bucketName_neq" Jsont.string bucket_name_neq;
      Input.opt "bucketName_notin" (Jsont.list Jsont.string) bucket_name_notin;
      Input.opt "bucketName_notlike" Jsont.string bucket_name_notlike;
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
      Input.opt "eyeballRegion" Jsont.string eyeball_region;
      Input.opt "eyeballRegion_geq" Jsont.string eyeball_region_geq;
      Input.opt "eyeballRegion_gt" Jsont.string eyeball_region_gt;
      Input.opt "eyeballRegion_ilike" Jsont.string eyeball_region_ilike;
      Input.opt "eyeballRegion_in" (Jsont.list Jsont.string) eyeball_region_in;
      Input.opt "eyeballRegion_leq" Jsont.string eyeball_region_leq;
      Input.opt "eyeballRegion_like" Jsont.string eyeball_region_like;
      Input.opt "eyeballRegion_lt" Jsont.string eyeball_region_lt;
      Input.opt "eyeballRegion_neq" Jsont.string eyeball_region_neq;
      Input.opt "eyeballRegion_notin" (Jsont.list Jsont.string)
        eyeball_region_notin;
      Input.opt "eyeballRegion_notlike" Jsont.string eyeball_region_notlike;
      Input.opt "objectName" Jsont.string object_name;
      Input.opt "objectName_geq" Jsont.string object_name_geq;
      Input.opt "objectName_gt" Jsont.string object_name_gt;
      Input.opt "objectName_ilike" Jsont.string object_name_ilike;
      Input.opt "objectName_in" (Jsont.list Jsont.string) object_name_in;
      Input.opt "objectName_leq" Jsont.string object_name_leq;
      Input.opt "objectName_like" Jsont.string object_name_like;
      Input.opt "objectName_lt" Jsont.string object_name_lt;
      Input.opt "objectName_neq" Jsont.string object_name_neq;
      Input.opt "objectName_notin" (Jsont.list Jsont.string) object_name_notin;
      Input.opt "objectName_notlike" Jsont.string object_name_notlike;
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
      Input.opt "storageClass" Jsont.string storage_class;
      Input.opt "storageClass_geq" Jsont.string storage_class_geq;
      Input.opt "storageClass_gt" Jsont.string storage_class_gt;
      Input.opt "storageClass_ilike" Jsont.string storage_class_ilike;
      Input.opt "storageClass_in" (Jsont.list Jsont.string) storage_class_in;
      Input.opt "storageClass_leq" Jsont.string storage_class_leq;
      Input.opt "storageClass_like" Jsont.string storage_class_like;
      Input.opt "storageClass_lt" Jsont.string storage_class_lt;
      Input.opt "storageClass_neq" Jsont.string storage_class_neq;
      Input.opt "storageClass_notin" (Jsont.list Jsont.string)
        storage_class_notin;
      Input.opt "storageClass_notlike" Jsont.string storage_class_notlike;
      Input.opt "tags_has" Jsont.string tags_has;
      Input.opt "tags_hasall" (Jsont.list Jsont.string) tags_hasall;
      Input.opt "tags_hasany" (Jsont.list Jsont.string) tags_hasany;
      Input.opt "tags_isempty" Jsont.bool tags_isempty;
      Input.opt "tags_nothas" Jsont.string tags_nothas;
    ]

(** [clear_and_ t] is [t] with [AND] set to [null]. *)
let clear_and_ (t : t) : t = Input.clear "AND" t

(** [clear_or_ t] is [t] with [OR] set to [null]. *)
let clear_or_ (t : t) : t = Input.clear "OR" t

(** [clear_action_status t] is [t] with [actionStatus] set to [null]. *)
let clear_action_status (t : t) : t = Input.clear "actionStatus" t

(** [clear_action_status_geq t] is [t] with [actionStatus_geq] set to [null]. *)
let clear_action_status_geq (t : t) : t = Input.clear "actionStatus_geq" t

(** [clear_action_status_gt t] is [t] with [actionStatus_gt] set to [null]. *)
let clear_action_status_gt (t : t) : t = Input.clear "actionStatus_gt" t

(** [clear_action_status_ilike t] is [t] with [actionStatus_ilike] set to
    [null]. *)
let clear_action_status_ilike (t : t) : t = Input.clear "actionStatus_ilike" t

(** [clear_action_status_in t] is [t] with [actionStatus_in] set to [null]. *)
let clear_action_status_in (t : t) : t = Input.clear "actionStatus_in" t

(** [clear_action_status_leq t] is [t] with [actionStatus_leq] set to [null]. *)
let clear_action_status_leq (t : t) : t = Input.clear "actionStatus_leq" t

(** [clear_action_status_like t] is [t] with [actionStatus_like] set to [null].
*)
let clear_action_status_like (t : t) : t = Input.clear "actionStatus_like" t

(** [clear_action_status_lt t] is [t] with [actionStatus_lt] set to [null]. *)
let clear_action_status_lt (t : t) : t = Input.clear "actionStatus_lt" t

(** [clear_action_status_neq t] is [t] with [actionStatus_neq] set to [null]. *)
let clear_action_status_neq (t : t) : t = Input.clear "actionStatus_neq" t

(** [clear_action_status_notin t] is [t] with [actionStatus_notin] set to
    [null]. *)
let clear_action_status_notin (t : t) : t = Input.clear "actionStatus_notin" t

(** [clear_action_status_notlike t] is [t] with [actionStatus_notlike] set to
    [null]. *)
let clear_action_status_notlike (t : t) : t =
  Input.clear "actionStatus_notlike" t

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

(** [clear_bucket_name t] is [t] with [bucketName] set to [null]. *)
let clear_bucket_name (t : t) : t = Input.clear "bucketName" t

(** [clear_bucket_name_geq t] is [t] with [bucketName_geq] set to [null]. *)
let clear_bucket_name_geq (t : t) : t = Input.clear "bucketName_geq" t

(** [clear_bucket_name_gt t] is [t] with [bucketName_gt] set to [null]. *)
let clear_bucket_name_gt (t : t) : t = Input.clear "bucketName_gt" t

(** [clear_bucket_name_ilike t] is [t] with [bucketName_ilike] set to [null]. *)
let clear_bucket_name_ilike (t : t) : t = Input.clear "bucketName_ilike" t

(** [clear_bucket_name_in t] is [t] with [bucketName_in] set to [null]. *)
let clear_bucket_name_in (t : t) : t = Input.clear "bucketName_in" t

(** [clear_bucket_name_leq t] is [t] with [bucketName_leq] set to [null]. *)
let clear_bucket_name_leq (t : t) : t = Input.clear "bucketName_leq" t

(** [clear_bucket_name_like t] is [t] with [bucketName_like] set to [null]. *)
let clear_bucket_name_like (t : t) : t = Input.clear "bucketName_like" t

(** [clear_bucket_name_lt t] is [t] with [bucketName_lt] set to [null]. *)
let clear_bucket_name_lt (t : t) : t = Input.clear "bucketName_lt" t

(** [clear_bucket_name_neq t] is [t] with [bucketName_neq] set to [null]. *)
let clear_bucket_name_neq (t : t) : t = Input.clear "bucketName_neq" t

(** [clear_bucket_name_notin t] is [t] with [bucketName_notin] set to [null]. *)
let clear_bucket_name_notin (t : t) : t = Input.clear "bucketName_notin" t

(** [clear_bucket_name_notlike t] is [t] with [bucketName_notlike] set to
    [null]. *)
let clear_bucket_name_notlike (t : t) : t = Input.clear "bucketName_notlike" t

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

(** [clear_eyeball_region t] is [t] with [eyeballRegion] set to [null]. *)
let clear_eyeball_region (t : t) : t = Input.clear "eyeballRegion" t

(** [clear_eyeball_region_geq t] is [t] with [eyeballRegion_geq] set to [null].
*)
let clear_eyeball_region_geq (t : t) : t = Input.clear "eyeballRegion_geq" t

(** [clear_eyeball_region_gt t] is [t] with [eyeballRegion_gt] set to [null]. *)
let clear_eyeball_region_gt (t : t) : t = Input.clear "eyeballRegion_gt" t

(** [clear_eyeball_region_ilike t] is [t] with [eyeballRegion_ilike] set to
    [null]. *)
let clear_eyeball_region_ilike (t : t) : t = Input.clear "eyeballRegion_ilike" t

(** [clear_eyeball_region_in t] is [t] with [eyeballRegion_in] set to [null]. *)
let clear_eyeball_region_in (t : t) : t = Input.clear "eyeballRegion_in" t

(** [clear_eyeball_region_leq t] is [t] with [eyeballRegion_leq] set to [null].
*)
let clear_eyeball_region_leq (t : t) : t = Input.clear "eyeballRegion_leq" t

(** [clear_eyeball_region_like t] is [t] with [eyeballRegion_like] set to
    [null]. *)
let clear_eyeball_region_like (t : t) : t = Input.clear "eyeballRegion_like" t

(** [clear_eyeball_region_lt t] is [t] with [eyeballRegion_lt] set to [null]. *)
let clear_eyeball_region_lt (t : t) : t = Input.clear "eyeballRegion_lt" t

(** [clear_eyeball_region_neq t] is [t] with [eyeballRegion_neq] set to [null].
*)
let clear_eyeball_region_neq (t : t) : t = Input.clear "eyeballRegion_neq" t

(** [clear_eyeball_region_notin t] is [t] with [eyeballRegion_notin] set to
    [null]. *)
let clear_eyeball_region_notin (t : t) : t = Input.clear "eyeballRegion_notin" t

(** [clear_eyeball_region_notlike t] is [t] with [eyeballRegion_notlike] set to
    [null]. *)
let clear_eyeball_region_notlike (t : t) : t =
  Input.clear "eyeballRegion_notlike" t

(** [clear_object_name t] is [t] with [objectName] set to [null]. *)
let clear_object_name (t : t) : t = Input.clear "objectName" t

(** [clear_object_name_geq t] is [t] with [objectName_geq] set to [null]. *)
let clear_object_name_geq (t : t) : t = Input.clear "objectName_geq" t

(** [clear_object_name_gt t] is [t] with [objectName_gt] set to [null]. *)
let clear_object_name_gt (t : t) : t = Input.clear "objectName_gt" t

(** [clear_object_name_ilike t] is [t] with [objectName_ilike] set to [null]. *)
let clear_object_name_ilike (t : t) : t = Input.clear "objectName_ilike" t

(** [clear_object_name_in t] is [t] with [objectName_in] set to [null]. *)
let clear_object_name_in (t : t) : t = Input.clear "objectName_in" t

(** [clear_object_name_leq t] is [t] with [objectName_leq] set to [null]. *)
let clear_object_name_leq (t : t) : t = Input.clear "objectName_leq" t

(** [clear_object_name_like t] is [t] with [objectName_like] set to [null]. *)
let clear_object_name_like (t : t) : t = Input.clear "objectName_like" t

(** [clear_object_name_lt t] is [t] with [objectName_lt] set to [null]. *)
let clear_object_name_lt (t : t) : t = Input.clear "objectName_lt" t

(** [clear_object_name_neq t] is [t] with [objectName_neq] set to [null]. *)
let clear_object_name_neq (t : t) : t = Input.clear "objectName_neq" t

(** [clear_object_name_notin t] is [t] with [objectName_notin] set to [null]. *)
let clear_object_name_notin (t : t) : t = Input.clear "objectName_notin" t

(** [clear_object_name_notlike t] is [t] with [objectName_notlike] set to
    [null]. *)
let clear_object_name_notlike (t : t) : t = Input.clear "objectName_notlike" t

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

(** [clear_storage_class t] is [t] with [storageClass] set to [null]. *)
let clear_storage_class (t : t) : t = Input.clear "storageClass" t

(** [clear_storage_class_geq t] is [t] with [storageClass_geq] set to [null]. *)
let clear_storage_class_geq (t : t) : t = Input.clear "storageClass_geq" t

(** [clear_storage_class_gt t] is [t] with [storageClass_gt] set to [null]. *)
let clear_storage_class_gt (t : t) : t = Input.clear "storageClass_gt" t

(** [clear_storage_class_ilike t] is [t] with [storageClass_ilike] set to
    [null]. *)
let clear_storage_class_ilike (t : t) : t = Input.clear "storageClass_ilike" t

(** [clear_storage_class_in t] is [t] with [storageClass_in] set to [null]. *)
let clear_storage_class_in (t : t) : t = Input.clear "storageClass_in" t

(** [clear_storage_class_leq t] is [t] with [storageClass_leq] set to [null]. *)
let clear_storage_class_leq (t : t) : t = Input.clear "storageClass_leq" t

(** [clear_storage_class_like t] is [t] with [storageClass_like] set to [null].
*)
let clear_storage_class_like (t : t) : t = Input.clear "storageClass_like" t

(** [clear_storage_class_lt t] is [t] with [storageClass_lt] set to [null]. *)
let clear_storage_class_lt (t : t) : t = Input.clear "storageClass_lt" t

(** [clear_storage_class_neq t] is [t] with [storageClass_neq] set to [null]. *)
let clear_storage_class_neq (t : t) : t = Input.clear "storageClass_neq" t

(** [clear_storage_class_notin t] is [t] with [storageClass_notin] set to
    [null]. *)
let clear_storage_class_notin (t : t) : t = Input.clear "storageClass_notin" t

(** [clear_storage_class_notlike t] is [t] with [storageClass_notlike] set to
    [null]. *)
let clear_storage_class_notlike (t : t) : t =
  Input.clear "storageClass_notlike" t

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
