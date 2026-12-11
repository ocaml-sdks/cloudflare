(** The object type [AccountQueueConsumerMetricsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_queue_consumer_metrics_adaptive_groups_dimensions

(** Message operation timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Message operation timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Message operation timestamp, truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Message operation timestamp, truncated to five minutes *)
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

(** Message operation timestamp, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The ID of the Queue *)
let queue_id : (string, t) Selection.t =
  Field.scalar "queueId" "string" Field.(non_null named) Jsont.string
