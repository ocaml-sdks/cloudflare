(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsDimensions].
*)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_dimensions

(** IATA airport code for the Cloudflare datacenter where the Durable Object
    invocation was handled. *)
let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** Request datetime, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request datetime *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of a minute *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Request datetime, truncated to start of a minute *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Request datetime, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of a minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The name of the script environment *)
let environment_name : (string, t) Selection.t =
  Field.scalar "environmentName" "string" Field.(non_null named) Jsont.string

(** Whether this invocation is for a preview. 1 if preview, 0 if not. *)
let is_preview : (int, t) Selection.t =
  Field.scalar "isPreview" "uint8" Field.(non_null named) Jsont.int

(** The name the Durable Object was created with *)
let name : (string, t) Selection.t =
  Field.scalar "name" "string" Field.(non_null named) Jsont.string

(** Durable Object namespace ID *)
let namespace_id : (string, t) Selection.t =
  Field.scalar "namespaceId" "string" Field.(non_null named) Jsont.string

(** Durable Object ID as a hex string *)
let object_id : (string, t) Selection.t =
  Field.scalar "objectId" "string" Field.(non_null named) Jsont.string

(** The name (slug) of the preview script. Requires an exact scriptName filter.
*)
let preview_slug : (string, t) Selection.t =
  Field.scalar "previewSlug" "string" Field.(non_null named) Jsont.string

(** The name of the script *)
let script_name : (string, t) Selection.t =
  Field.scalar "scriptName" "string" Field.(non_null named) Jsont.string

(** The version of the Worker *)
let script_version : (string, t) Selection.t =
  Field.scalar "scriptVersion" "string" Field.(non_null named) Jsont.string

(** Status of the worker invocation *)
let status : (string, t) Selection.t =
  Field.scalar "status" "string" Field.(non_null named) Jsont.string

(** Type of invocation *)
let type_ : (string, t) Selection.t =
  Field.scalar "type" "string" Field.(non_null named) Jsont.string
