(** The input object [AccountD1AnalyticsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?and_ ?or_ ?database_id ?database_id_geq ?database_id_gt
    ?database_id_ilike ?database_id_in ?database_id_leq ?database_id_like
    ?database_id_lt ?database_id_neq ?database_id_notin ?database_id_notlike
    ?database_role ?database_role_geq ?database_role_gt ?database_role_ilike
    ?database_role_in ?database_role_leq ?database_role_like ?database_role_lt
    ?database_role_neq ?database_role_notin ?database_role_notlike ?date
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
    ?datetime_neq ?datetime_notin ?served_by_instance ?served_by_instance_geq
    ?served_by_instance_gt ?served_by_instance_ilike ?served_by_instance_in
    ?served_by_instance_leq ?served_by_instance_like ?served_by_instance_lt
    ?served_by_instance_neq ?served_by_instance_notin
    ?served_by_instance_notlike ?served_by_region ?served_by_region_geq
    ?served_by_region_gt ?served_by_region_ilike ?served_by_region_in
    ?served_by_region_leq ?served_by_region_like ?served_by_region_lt
    ?served_by_region_neq ?served_by_region_notin ?served_by_region_notlike () :
    t =
  Input.make
    [
      Input.opt "AND" (Jsont.list Input.jsont)
        (and_
          : Types.account_d1_analytics_adaptive_groups_filter_input_object list
            option);
      Input.opt "OR" (Jsont.list Input.jsont)
        (or_
          : Types.account_d1_analytics_adaptive_groups_filter_input_object list
            option);
      Input.opt "databaseId" Jsont.string database_id;
      Input.opt "databaseId_geq" Jsont.string database_id_geq;
      Input.opt "databaseId_gt" Jsont.string database_id_gt;
      Input.opt "databaseId_ilike" Jsont.string database_id_ilike;
      Input.opt "databaseId_in" (Jsont.list Jsont.string) database_id_in;
      Input.opt "databaseId_leq" Jsont.string database_id_leq;
      Input.opt "databaseId_like" Jsont.string database_id_like;
      Input.opt "databaseId_lt" Jsont.string database_id_lt;
      Input.opt "databaseId_neq" Jsont.string database_id_neq;
      Input.opt "databaseId_notin" (Jsont.list Jsont.string) database_id_notin;
      Input.opt "databaseId_notlike" Jsont.string database_id_notlike;
      Input.opt "databaseRole" Jsont.string database_role;
      Input.opt "databaseRole_geq" Jsont.string database_role_geq;
      Input.opt "databaseRole_gt" Jsont.string database_role_gt;
      Input.opt "databaseRole_ilike" Jsont.string database_role_ilike;
      Input.opt "databaseRole_in" (Jsont.list Jsont.string) database_role_in;
      Input.opt "databaseRole_leq" Jsont.string database_role_leq;
      Input.opt "databaseRole_like" Jsont.string database_role_like;
      Input.opt "databaseRole_lt" Jsont.string database_role_lt;
      Input.opt "databaseRole_neq" Jsont.string database_role_neq;
      Input.opt "databaseRole_notin" (Jsont.list Jsont.string)
        database_role_notin;
      Input.opt "databaseRole_notlike" Jsont.string database_role_notlike;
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
      Input.opt "servedByInstance" Jsont.string served_by_instance;
      Input.opt "servedByInstance_geq" Jsont.string served_by_instance_geq;
      Input.opt "servedByInstance_gt" Jsont.string served_by_instance_gt;
      Input.opt "servedByInstance_ilike" Jsont.string served_by_instance_ilike;
      Input.opt "servedByInstance_in" (Jsont.list Jsont.string)
        served_by_instance_in;
      Input.opt "servedByInstance_leq" Jsont.string served_by_instance_leq;
      Input.opt "servedByInstance_like" Jsont.string served_by_instance_like;
      Input.opt "servedByInstance_lt" Jsont.string served_by_instance_lt;
      Input.opt "servedByInstance_neq" Jsont.string served_by_instance_neq;
      Input.opt "servedByInstance_notin" (Jsont.list Jsont.string)
        served_by_instance_notin;
      Input.opt "servedByInstance_notlike" Jsont.string
        served_by_instance_notlike;
      Input.opt "servedByRegion" Jsont.string served_by_region;
      Input.opt "servedByRegion_geq" Jsont.string served_by_region_geq;
      Input.opt "servedByRegion_gt" Jsont.string served_by_region_gt;
      Input.opt "servedByRegion_ilike" Jsont.string served_by_region_ilike;
      Input.opt "servedByRegion_in" (Jsont.list Jsont.string)
        served_by_region_in;
      Input.opt "servedByRegion_leq" Jsont.string served_by_region_leq;
      Input.opt "servedByRegion_like" Jsont.string served_by_region_like;
      Input.opt "servedByRegion_lt" Jsont.string served_by_region_lt;
      Input.opt "servedByRegion_neq" Jsont.string served_by_region_neq;
      Input.opt "servedByRegion_notin" (Jsont.list Jsont.string)
        served_by_region_notin;
      Input.opt "servedByRegion_notlike" Jsont.string served_by_region_notlike;
    ]

(** [clear_and_ t] is [t] with [AND] set to [null]. *)
let clear_and_ (t : t) : t = Input.clear "AND" t

(** [clear_or_ t] is [t] with [OR] set to [null]. *)
let clear_or_ (t : t) : t = Input.clear "OR" t

(** [clear_database_id t] is [t] with [databaseId] set to [null]. *)
let clear_database_id (t : t) : t = Input.clear "databaseId" t

(** [clear_database_id_geq t] is [t] with [databaseId_geq] set to [null]. *)
let clear_database_id_geq (t : t) : t = Input.clear "databaseId_geq" t

(** [clear_database_id_gt t] is [t] with [databaseId_gt] set to [null]. *)
let clear_database_id_gt (t : t) : t = Input.clear "databaseId_gt" t

(** [clear_database_id_ilike t] is [t] with [databaseId_ilike] set to [null]. *)
let clear_database_id_ilike (t : t) : t = Input.clear "databaseId_ilike" t

(** [clear_database_id_in t] is [t] with [databaseId_in] set to [null]. *)
let clear_database_id_in (t : t) : t = Input.clear "databaseId_in" t

(** [clear_database_id_leq t] is [t] with [databaseId_leq] set to [null]. *)
let clear_database_id_leq (t : t) : t = Input.clear "databaseId_leq" t

(** [clear_database_id_like t] is [t] with [databaseId_like] set to [null]. *)
let clear_database_id_like (t : t) : t = Input.clear "databaseId_like" t

(** [clear_database_id_lt t] is [t] with [databaseId_lt] set to [null]. *)
let clear_database_id_lt (t : t) : t = Input.clear "databaseId_lt" t

(** [clear_database_id_neq t] is [t] with [databaseId_neq] set to [null]. *)
let clear_database_id_neq (t : t) : t = Input.clear "databaseId_neq" t

(** [clear_database_id_notin t] is [t] with [databaseId_notin] set to [null]. *)
let clear_database_id_notin (t : t) : t = Input.clear "databaseId_notin" t

(** [clear_database_id_notlike t] is [t] with [databaseId_notlike] set to
    [null]. *)
let clear_database_id_notlike (t : t) : t = Input.clear "databaseId_notlike" t

(** [clear_database_role t] is [t] with [databaseRole] set to [null]. *)
let clear_database_role (t : t) : t = Input.clear "databaseRole" t

(** [clear_database_role_geq t] is [t] with [databaseRole_geq] set to [null]. *)
let clear_database_role_geq (t : t) : t = Input.clear "databaseRole_geq" t

(** [clear_database_role_gt t] is [t] with [databaseRole_gt] set to [null]. *)
let clear_database_role_gt (t : t) : t = Input.clear "databaseRole_gt" t

(** [clear_database_role_ilike t] is [t] with [databaseRole_ilike] set to
    [null]. *)
let clear_database_role_ilike (t : t) : t = Input.clear "databaseRole_ilike" t

(** [clear_database_role_in t] is [t] with [databaseRole_in] set to [null]. *)
let clear_database_role_in (t : t) : t = Input.clear "databaseRole_in" t

(** [clear_database_role_leq t] is [t] with [databaseRole_leq] set to [null]. *)
let clear_database_role_leq (t : t) : t = Input.clear "databaseRole_leq" t

(** [clear_database_role_like t] is [t] with [databaseRole_like] set to [null].
*)
let clear_database_role_like (t : t) : t = Input.clear "databaseRole_like" t

(** [clear_database_role_lt t] is [t] with [databaseRole_lt] set to [null]. *)
let clear_database_role_lt (t : t) : t = Input.clear "databaseRole_lt" t

(** [clear_database_role_neq t] is [t] with [databaseRole_neq] set to [null]. *)
let clear_database_role_neq (t : t) : t = Input.clear "databaseRole_neq" t

(** [clear_database_role_notin t] is [t] with [databaseRole_notin] set to
    [null]. *)
let clear_database_role_notin (t : t) : t = Input.clear "databaseRole_notin" t

(** [clear_database_role_notlike t] is [t] with [databaseRole_notlike] set to
    [null]. *)
let clear_database_role_notlike (t : t) : t =
  Input.clear "databaseRole_notlike" t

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

(** [clear_served_by_instance t] is [t] with [servedByInstance] set to [null].
*)
let clear_served_by_instance (t : t) : t = Input.clear "servedByInstance" t

(** [clear_served_by_instance_geq t] is [t] with [servedByInstance_geq] set to
    [null]. *)
let clear_served_by_instance_geq (t : t) : t =
  Input.clear "servedByInstance_geq" t

(** [clear_served_by_instance_gt t] is [t] with [servedByInstance_gt] set to
    [null]. *)
let clear_served_by_instance_gt (t : t) : t =
  Input.clear "servedByInstance_gt" t

(** [clear_served_by_instance_ilike t] is [t] with [servedByInstance_ilike] set
    to [null]. *)
let clear_served_by_instance_ilike (t : t) : t =
  Input.clear "servedByInstance_ilike" t

(** [clear_served_by_instance_in t] is [t] with [servedByInstance_in] set to
    [null]. *)
let clear_served_by_instance_in (t : t) : t =
  Input.clear "servedByInstance_in" t

(** [clear_served_by_instance_leq t] is [t] with [servedByInstance_leq] set to
    [null]. *)
let clear_served_by_instance_leq (t : t) : t =
  Input.clear "servedByInstance_leq" t

(** [clear_served_by_instance_like t] is [t] with [servedByInstance_like] set to
    [null]. *)
let clear_served_by_instance_like (t : t) : t =
  Input.clear "servedByInstance_like" t

(** [clear_served_by_instance_lt t] is [t] with [servedByInstance_lt] set to
    [null]. *)
let clear_served_by_instance_lt (t : t) : t =
  Input.clear "servedByInstance_lt" t

(** [clear_served_by_instance_neq t] is [t] with [servedByInstance_neq] set to
    [null]. *)
let clear_served_by_instance_neq (t : t) : t =
  Input.clear "servedByInstance_neq" t

(** [clear_served_by_instance_notin t] is [t] with [servedByInstance_notin] set
    to [null]. *)
let clear_served_by_instance_notin (t : t) : t =
  Input.clear "servedByInstance_notin" t

(** [clear_served_by_instance_notlike t] is [t] with [servedByInstance_notlike]
    set to [null]. *)
let clear_served_by_instance_notlike (t : t) : t =
  Input.clear "servedByInstance_notlike" t

(** [clear_served_by_region t] is [t] with [servedByRegion] set to [null]. *)
let clear_served_by_region (t : t) : t = Input.clear "servedByRegion" t

(** [clear_served_by_region_geq t] is [t] with [servedByRegion_geq] set to
    [null]. *)
let clear_served_by_region_geq (t : t) : t = Input.clear "servedByRegion_geq" t

(** [clear_served_by_region_gt t] is [t] with [servedByRegion_gt] set to [null].
*)
let clear_served_by_region_gt (t : t) : t = Input.clear "servedByRegion_gt" t

(** [clear_served_by_region_ilike t] is [t] with [servedByRegion_ilike] set to
    [null]. *)
let clear_served_by_region_ilike (t : t) : t =
  Input.clear "servedByRegion_ilike" t

(** [clear_served_by_region_in t] is [t] with [servedByRegion_in] set to [null].
*)
let clear_served_by_region_in (t : t) : t = Input.clear "servedByRegion_in" t

(** [clear_served_by_region_leq t] is [t] with [servedByRegion_leq] set to
    [null]. *)
let clear_served_by_region_leq (t : t) : t = Input.clear "servedByRegion_leq" t

(** [clear_served_by_region_like t] is [t] with [servedByRegion_like] set to
    [null]. *)
let clear_served_by_region_like (t : t) : t =
  Input.clear "servedByRegion_like" t

(** [clear_served_by_region_lt t] is [t] with [servedByRegion_lt] set to [null].
*)
let clear_served_by_region_lt (t : t) : t = Input.clear "servedByRegion_lt" t

(** [clear_served_by_region_neq t] is [t] with [servedByRegion_neq] set to
    [null]. *)
let clear_served_by_region_neq (t : t) : t = Input.clear "servedByRegion_neq" t

(** [clear_served_by_region_notin t] is [t] with [servedByRegion_notin] set to
    [null]. *)
let clear_served_by_region_notin (t : t) : t =
  Input.clear "servedByRegion_notin" t

(** [clear_served_by_region_notlike t] is [t] with [servedByRegion_notlike] set
    to [null]. *)
let clear_served_by_region_notlike (t : t) : t =
  Input.clear "servedByRegion_notlike" t
