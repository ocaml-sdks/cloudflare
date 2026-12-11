(** The object type [AccountHyperdriveQueriesAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_hyperdrive_queries_adaptive_groups_dimensions

(** The cache status of the Hyperdrive query event *)
let cache_status : (string, t) Selection.t =
  Field.scalar "cacheStatus" "string" Field.(non_null named) Jsont.string

(** IATA airport code for the Cloudflare datacenter where the query was handled.
*)
let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** The ID of the Hyperdrive Config *)
let config_id : (string, t) Selection.t =
  Field.scalar "configId" "string" Field.(non_null named) Jsont.string

(** Hyperdrive query event timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Hyperdrive query event timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Hyperdrive query event timestamp, truncated to start of fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Hyperdrive query event timestamp, truncated to start of five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Hyperdrive query event timestamp, truncated to start of hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Hyperdrive query event timestamp, truncated to start of minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The result of the Hyperdrive event: 'error' or 'complete'. Error events may
    not have complete data. *)
let event_status : (string, t) Selection.t =
  Field.scalar "eventStatus" "string" Field.(non_null named) Jsont.string

(** Whether the query originates from a Hyperdrive config on the free tier *)
let is_free : (string, t) Selection.t =
  Field.scalar "isFree" "string" Field.(non_null named) Jsont.string
