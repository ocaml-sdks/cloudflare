(** The object type [AccountDurableObjectsSqlStorageGroupsDimensions]. *)

open Graphql_select

type t = Types.account_durable_objects_sql_storage_groups_dimensions

(** Datetime that the storage usage was recorded, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Datetime that the storage usage was recorded *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Datetime that the storage usage was recorded, truncated to fifteen minutes
*)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Datetime that the storage usage was recorded, truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Datetime that the storage usage was recorded, truncated to start of an hour
*)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Datetime that the storage usage was recorded, truncated to start of a minute
*)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Datetime that the storage usage was recorded, truncated to start of six hour
    window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** Durable Object namespace ID *)
let namespace_id : (string, t) Selection.t =
  Field.scalar "namespaceId" "string" Field.(non_null named) Jsont.string
