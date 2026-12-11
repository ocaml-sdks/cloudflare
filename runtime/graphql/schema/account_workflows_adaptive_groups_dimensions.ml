(** The object type [AccountWorkflowsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_dimensions

(** The date when instance was triggered *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the workflow event occurred *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Event type *)
let event_type : (string, t) Selection.t =
  Field.scalar "eventType" "string" Field.(non_null named) Jsont.string

(** Instance Id *)
let instance_id : (string, t) Selection.t =
  Field.scalar "instanceId" "string" Field.(non_null named) Jsont.string

(** Workflow name *)
let workflow_name : (string, t) Selection.t =
  Field.scalar "workflowName" "string" Field.(non_null named) Jsont.string
