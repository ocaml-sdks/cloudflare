(** The object type [AccountD1AnalyticsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_dimensions

(** The UUID of a D1 database *)
let database_id : (string, t) Selection.t =
  Field.scalar "databaseId" "string" Field.(non_null named) Jsont.string

(** The role of the D1 database that served the request. One of \[primary,
    replica\] *)
let database_role : (string, t) Selection.t =
  Field.scalar "databaseRole" "string" Field.(non_null named) Jsont.string

(** The date the D1 request was received *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the D1 request was received *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the D1 request was received truncated to fifteen minutes
*)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the D1 request was received truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the D1 request was received truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the D1 request was received truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the D1 request was received truncated to start of six hour
    window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** A consistent identifier of the D1 database instance (whether primary or
    replica) that served the request. *)
let served_by_instance : (string, t) Selection.t =
  Field.scalar "servedByInstance" "string" Field.(non_null named) Jsont.string

(** The region of the D1 database that served the request. One of \[WNAM, ENAM,
    WEUR, EEUR, APAC, OC\] *)
let served_by_region : (string, t) Selection.t =
  Field.scalar "servedByRegion" "string" Field.(non_null named) Jsont.string
