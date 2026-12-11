(** The object type [AccountD1QueriesAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_d1_queries_adaptive_groups_dimensions

(** The UUID of a D1 database *)
let database_id : (string, t) Selection.t =
  Field.scalar "databaseId" "string" Field.(non_null named) Jsont.string

(** The role of the D1 database that served the request. One of \[primary,
    replica\] *)
let database_role : (string, t) Selection.t =
  Field.scalar "databaseRole" "string" Field.(non_null named) Jsont.string

(** D1 query sample timestamp *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** D1 query sample timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** D1 query sample timestamp, truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** D1 query sample timestamp, truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** D1 query sample timestamp, truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** D1 query sample timestamp, truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** D1 query sample timestamp, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The error D1 returned (if any) after attempting to run a query. *)
let error : (string, t) Selection.t =
  Field.scalar "error" "string" Field.(non_null named) Jsont.string

(** The SQL query that ran on a D1 database, with parameterized values replaced
    with placeholders. *)
let query : (string, t) Selection.t =
  Field.scalar "query" "string" Field.(non_null named) Jsont.string

(** A consistent identifier of the D1 database instance (whether primary or
    replica) that served the request. *)
let served_by_instance : (string, t) Selection.t =
  Field.scalar "servedByInstance" "string" Field.(non_null named) Jsont.string

(** The region of the D1 database that served the request. One of \[WNAM, ENAM,
    WEUR, EEUR, APAC, OC\] *)
let served_by_region : (string, t) Selection.t =
  Field.scalar "servedByRegion" "string" Field.(non_null named) Jsont.string
