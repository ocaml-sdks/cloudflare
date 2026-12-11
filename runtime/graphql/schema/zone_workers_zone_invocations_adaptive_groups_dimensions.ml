(** The object type [ZoneWorkersZoneInvocationsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_dimensions

(** Worker script Id *)
let constant_script_id : (int64, t) Selection.t =
  Field.scalar "constantScriptId" "uint32" Field.(non_null named) Scalar.int

(** Request datetime, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request datetime *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** Origin HTTP response code *)
let http_response_status : (int, t) Selection.t =
  Field.scalar "httpResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** Status of the worker invocation *)
let status : (string, t) Selection.t =
  Field.scalar "status" "string" Field.(non_null named) Jsont.string
