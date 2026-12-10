(** The object type [AccountD1StorageAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_d1_storage_adaptive_groups_dimensions

(** The UUID of a D1 database *)
let database_id : (string, t) Selection.t =
  Field.scalar "databaseId" "string" Field.(non_null named) Jsont.string

(** D1 storage sample timestamp *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** D1 storage sample timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** D1 storage sample timestamp, truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** D1 storage sample timestamp, truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** D1 storage sample timestamp, truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** D1 storage sample timestamp, truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** D1 storage sample timestamp, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time
