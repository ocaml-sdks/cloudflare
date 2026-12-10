(** The object type [AccountKvOperationsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_dimensions

(** The type of the action (read, write, delete, list) *)
let action_type : (string, t) Selection.t =
  Field.scalar "actionType" "string" Field.(non_null named) Jsont.string

(** Message operation timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Message operation timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Message operation timestamp, truncated to start of fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Message operation timestamp, truncated to start of five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Message operation timestamp, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Message operation timestamp, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The hexa-encoded namespace id *)
let namespace_id : (string, t) Selection.t =
  Field.scalar "namespaceId" "string" Field.(non_null named) Jsont.string

(** The http status code of the response. *)
let response_status_code : (int, t) Selection.t =
  Field.scalar "responseStatusCode" "uint16" Field.(non_null named) Jsont.int

(** The result of the action (hot_read, cold_read, deleted, uploaded, error,
    not_found) *)
let result : (string, t) Selection.t =
  Field.scalar "result" "string" Field.(non_null named) Jsont.string
