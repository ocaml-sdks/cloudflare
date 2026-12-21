(** The object type [AccountQueueBacklogAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_queue_backlog_adaptive_groups_dimensions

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

(** Beta. Value of a specific resource tag on the queue when the message
    operation was recorded. Returns an empty string when the tag is absent or
    its value is empty. Requires the name argument. Grouping by tag without
    queueId averages the backlog over every sampled message operation from all
    queues with that tag value, so queues with more sampled rows carry more
    weight. The result is not a total across queues. *)
let tag ?name () : (string, t) Selection.t =
  Field.scalar "tag" "string"
    Field.(non_null named)
    ~args:[ Field.opt "name" "string" Jsont.string name ]
    Jsont.string
