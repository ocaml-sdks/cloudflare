(** The input object
    [AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t =
  Types.account_queue_message_operations_adaptive_groups_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?action_type ?action_type_geq ?action_type_gt
    ?action_type_ilike ?action_type_in ?action_type_leq ?action_type_like
    ?action_type_lt ?action_type_neq ?action_type_notin ?action_type_notlike
    ?consumer_type ?consumer_type_geq ?consumer_type_gt ?consumer_type_ilike
    ?consumer_type_in ?consumer_type_leq ?consumer_type_like ?consumer_type_lt
    ?consumer_type_neq ?consumer_type_notin ?consumer_type_notlike ?date
    ?date_geq ?date_gt ?date_in ?date_leq ?date_lt ?date_neq ?date_notin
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
    ?datetime_neq ?datetime_notin ?outcome ?outcome_geq ?outcome_gt
    ?outcome_ilike ?outcome_in ?outcome_leq ?outcome_like ?outcome_lt
    ?outcome_neq ?outcome_notin ?outcome_notlike ?queue_id ?queue_id_geq
    ?queue_id_gt ?queue_id_ilike ?queue_id_in ?queue_id_leq ?queue_id_like
    ?queue_id_lt ?queue_id_neq ?queue_id_notin ?queue_id_notlike ?tags_has
    ?tags_hasall ?tags_hasany ?tags_isempty ?tags_nothas () : t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types
            .account_queue_message_operations_adaptive_groups_filter_input_object
            list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types
            .account_queue_message_operations_adaptive_groups_filter_input_object
            list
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
      Input.opt "consumerType" Jsont.string consumer_type;
      Input.opt "consumerType_geq" Jsont.string consumer_type_geq;
      Input.opt "consumerType_gt" Jsont.string consumer_type_gt;
      Input.opt "consumerType_ilike" Jsont.string consumer_type_ilike;
      Input.opt "consumerType_in" (Jsont.list Jsont.string) consumer_type_in;
      Input.opt "consumerType_leq" Jsont.string consumer_type_leq;
      Input.opt "consumerType_like" Jsont.string consumer_type_like;
      Input.opt "consumerType_lt" Jsont.string consumer_type_lt;
      Input.opt "consumerType_neq" Jsont.string consumer_type_neq;
      Input.opt "consumerType_notin" (Jsont.list Jsont.string)
        consumer_type_notin;
      Input.opt "consumerType_notlike" Jsont.string consumer_type_notlike;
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
      Input.opt "outcome" Jsont.string outcome;
      Input.opt "outcome_geq" Jsont.string outcome_geq;
      Input.opt "outcome_gt" Jsont.string outcome_gt;
      Input.opt "outcome_ilike" Jsont.string outcome_ilike;
      Input.opt "outcome_in" (Jsont.list Jsont.string) outcome_in;
      Input.opt "outcome_leq" Jsont.string outcome_leq;
      Input.opt "outcome_like" Jsont.string outcome_like;
      Input.opt "outcome_lt" Jsont.string outcome_lt;
      Input.opt "outcome_neq" Jsont.string outcome_neq;
      Input.opt "outcome_notin" (Jsont.list Jsont.string) outcome_notin;
      Input.opt "outcome_notlike" Jsont.string outcome_notlike;
      Input.opt "queueId" Jsont.string queue_id;
      Input.opt "queueId_geq" Jsont.string queue_id_geq;
      Input.opt "queueId_gt" Jsont.string queue_id_gt;
      Input.opt "queueId_ilike" Jsont.string queue_id_ilike;
      Input.opt "queueId_in" (Jsont.list Jsont.string) queue_id_in;
      Input.opt "queueId_leq" Jsont.string queue_id_leq;
      Input.opt "queueId_like" Jsont.string queue_id_like;
      Input.opt "queueId_lt" Jsont.string queue_id_lt;
      Input.opt "queueId_neq" Jsont.string queue_id_neq;
      Input.opt "queueId_notin" (Jsont.list Jsont.string) queue_id_notin;
      Input.opt "queueId_notlike" Jsont.string queue_id_notlike;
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

(** [clear_consumer_type t] is [t] with [consumerType] set to [null]. *)
let clear_consumer_type (t : t) : t = Input.clear "consumerType" t

(** [clear_consumer_type_geq t] is [t] with [consumerType_geq] set to [null]. *)
let clear_consumer_type_geq (t : t) : t = Input.clear "consumerType_geq" t

(** [clear_consumer_type_gt t] is [t] with [consumerType_gt] set to [null]. *)
let clear_consumer_type_gt (t : t) : t = Input.clear "consumerType_gt" t

(** [clear_consumer_type_ilike t] is [t] with [consumerType_ilike] set to
    [null]. *)
let clear_consumer_type_ilike (t : t) : t = Input.clear "consumerType_ilike" t

(** [clear_consumer_type_in t] is [t] with [consumerType_in] set to [null]. *)
let clear_consumer_type_in (t : t) : t = Input.clear "consumerType_in" t

(** [clear_consumer_type_leq t] is [t] with [consumerType_leq] set to [null]. *)
let clear_consumer_type_leq (t : t) : t = Input.clear "consumerType_leq" t

(** [clear_consumer_type_like t] is [t] with [consumerType_like] set to [null].
*)
let clear_consumer_type_like (t : t) : t = Input.clear "consumerType_like" t

(** [clear_consumer_type_lt t] is [t] with [consumerType_lt] set to [null]. *)
let clear_consumer_type_lt (t : t) : t = Input.clear "consumerType_lt" t

(** [clear_consumer_type_neq t] is [t] with [consumerType_neq] set to [null]. *)
let clear_consumer_type_neq (t : t) : t = Input.clear "consumerType_neq" t

(** [clear_consumer_type_notin t] is [t] with [consumerType_notin] set to
    [null]. *)
let clear_consumer_type_notin (t : t) : t = Input.clear "consumerType_notin" t

(** [clear_consumer_type_notlike t] is [t] with [consumerType_notlike] set to
    [null]. *)
let clear_consumer_type_notlike (t : t) : t =
  Input.clear "consumerType_notlike" t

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

(** [clear_outcome t] is [t] with [outcome] set to [null]. *)
let clear_outcome (t : t) : t = Input.clear "outcome" t

(** [clear_outcome_geq t] is [t] with [outcome_geq] set to [null]. *)
let clear_outcome_geq (t : t) : t = Input.clear "outcome_geq" t

(** [clear_outcome_gt t] is [t] with [outcome_gt] set to [null]. *)
let clear_outcome_gt (t : t) : t = Input.clear "outcome_gt" t

(** [clear_outcome_ilike t] is [t] with [outcome_ilike] set to [null]. *)
let clear_outcome_ilike (t : t) : t = Input.clear "outcome_ilike" t

(** [clear_outcome_in t] is [t] with [outcome_in] set to [null]. *)
let clear_outcome_in (t : t) : t = Input.clear "outcome_in" t

(** [clear_outcome_leq t] is [t] with [outcome_leq] set to [null]. *)
let clear_outcome_leq (t : t) : t = Input.clear "outcome_leq" t

(** [clear_outcome_like t] is [t] with [outcome_like] set to [null]. *)
let clear_outcome_like (t : t) : t = Input.clear "outcome_like" t

(** [clear_outcome_lt t] is [t] with [outcome_lt] set to [null]. *)
let clear_outcome_lt (t : t) : t = Input.clear "outcome_lt" t

(** [clear_outcome_neq t] is [t] with [outcome_neq] set to [null]. *)
let clear_outcome_neq (t : t) : t = Input.clear "outcome_neq" t

(** [clear_outcome_notin t] is [t] with [outcome_notin] set to [null]. *)
let clear_outcome_notin (t : t) : t = Input.clear "outcome_notin" t

(** [clear_outcome_notlike t] is [t] with [outcome_notlike] set to [null]. *)
let clear_outcome_notlike (t : t) : t = Input.clear "outcome_notlike" t

(** [clear_queue_id t] is [t] with [queueId] set to [null]. *)
let clear_queue_id (t : t) : t = Input.clear "queueId" t

(** [clear_queue_id_geq t] is [t] with [queueId_geq] set to [null]. *)
let clear_queue_id_geq (t : t) : t = Input.clear "queueId_geq" t

(** [clear_queue_id_gt t] is [t] with [queueId_gt] set to [null]. *)
let clear_queue_id_gt (t : t) : t = Input.clear "queueId_gt" t

(** [clear_queue_id_ilike t] is [t] with [queueId_ilike] set to [null]. *)
let clear_queue_id_ilike (t : t) : t = Input.clear "queueId_ilike" t

(** [clear_queue_id_in t] is [t] with [queueId_in] set to [null]. *)
let clear_queue_id_in (t : t) : t = Input.clear "queueId_in" t

(** [clear_queue_id_leq t] is [t] with [queueId_leq] set to [null]. *)
let clear_queue_id_leq (t : t) : t = Input.clear "queueId_leq" t

(** [clear_queue_id_like t] is [t] with [queueId_like] set to [null]. *)
let clear_queue_id_like (t : t) : t = Input.clear "queueId_like" t

(** [clear_queue_id_lt t] is [t] with [queueId_lt] set to [null]. *)
let clear_queue_id_lt (t : t) : t = Input.clear "queueId_lt" t

(** [clear_queue_id_neq t] is [t] with [queueId_neq] set to [null]. *)
let clear_queue_id_neq (t : t) : t = Input.clear "queueId_neq" t

(** [clear_queue_id_notin t] is [t] with [queueId_notin] set to [null]. *)
let clear_queue_id_notin (t : t) : t = Input.clear "queueId_notin" t

(** [clear_queue_id_notlike t] is [t] with [queueId_notlike] set to [null]. *)
let clear_queue_id_notlike (t : t) : t = Input.clear "queueId_notlike" t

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
