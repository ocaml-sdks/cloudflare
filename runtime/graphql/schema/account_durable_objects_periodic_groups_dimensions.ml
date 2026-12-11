(** The object type [AccountDurableObjectsPeriodicGroupsDimensions]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_dimensions

(** Configured Durable Object memory limit in MB
    (limits.durable_object_memory_mb); 0 = unset (128MB) *)
let actor_memory_mb : (int64, t) Selection.t =
  Field.scalar "actorMemoryMb" "uint32" Field.(non_null named) Scalar.int

(** IATA airport code for the Cloudflare datacenter where the Durable Object
    ran. *)
let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** Datetime the metrics period started, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Datetime the metrics period started *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Datetime the metrics period started, truncated to start of a minute *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Datetime the metrics period started, truncated to start of a minute *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Datetime the metrics period started, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Datetime the metrics period started, truncated to start of a minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Datetime the metrics period started, truncated to start of six hour window
*)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The name the Durable Object was created with *)
let name : (string, t) Selection.t =
  Field.scalar "name" "string" Field.(non_null named) Jsont.string

(** Durable Object namespace ID *)
let namespace_id : (string, t) Selection.t =
  Field.scalar "namespaceId" "string" Field.(non_null named) Jsont.string

(** Durable Object ID as a hex string *)
let object_id : (string, t) Selection.t =
  Field.scalar "objectId" "string" Field.(non_null named) Jsont.string
