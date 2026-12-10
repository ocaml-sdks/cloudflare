(** The object type [AccountWorkersSubrequestsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_dimensions

(** Cache status *)
let cache_status : (int64, t) Selection.t =
  Field.scalar "cacheStatus" "uint64" Field.(non_null named) Scalar.int

(** IATA airport code for the Cloudflare datacenter where the subrequest was
    handled. *)
let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** Request datetime, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request datetime *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time of the event truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time of the event truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Request datetime, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The name of the script environment *)
let environment_name : (string, t) Selection.t =
  Field.scalar "environmentName" "string" Field.(non_null named) Jsont.string

(** The hostname of the subrequest *)
let hostname : (string, t) Selection.t =
  Field.scalar "hostname" "string" Field.(non_null named) Jsont.string

(** Origin HTTP response code *)
let http_response_status : (int64, t) Selection.t =
  Field.scalar "httpResponseStatus" "uint64" Field.(non_null named) Scalar.int

(** Whether this invocation is for a preview. 1 if preview, 0 if not. *)
let is_preview : (int, t) Selection.t =
  Field.scalar "isPreview" "uint8" Field.(non_null named) Jsont.int

(** The name (slug) of the preview script. Requires an exact scriptName filter.
*)
let preview_slug : (string, t) Selection.t =
  Field.scalar "previewSlug" "string" Field.(non_null named) Jsont.string

(** The outcome of the subrequest *)
let request_outcome : (string, t) Selection.t =
  Field.scalar "requestOutcome" "string" Field.(non_null named) Jsont.string

(** The name of the script *)
let script_name : (string, t) Selection.t =
  Field.scalar "scriptName" "string" Field.(non_null named) Jsont.string

(** The version of the Worker *)
let script_version : (string, t) Selection.t =
  Field.scalar "scriptVersion" "string" Field.(non_null named) Jsont.string

(** Usage model of the worker invocation *)
let usage_model : (string, t) Selection.t =
  Field.scalar "usageModel" "string" Field.(non_null named) Jsont.string
