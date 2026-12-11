(** The object type [AccountWorkersAnalyticsEngineAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_workers_analytics_engine_adaptive_groups_dimensions

(** The dataset name *)
let dataset : (string, t) Selection.t =
  Field.scalar "dataset" "string" Field.(non_null named) Jsont.string

(** The date the event occurred *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the event occurred *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the event occurred truncated to a multiple of 15 minutes
*)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the event occurred truncated to a multiple of 5 minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the event occurred truncated to the start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the event occurred truncated to the start of a minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time
