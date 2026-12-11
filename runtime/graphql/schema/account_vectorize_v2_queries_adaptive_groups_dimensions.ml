(** The object type [AccountVectorizeV2QueriesAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_dimensions

(** Vectorize queries event timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Vectorize queries event timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Vectorize queries event timestamp, truncated to start of hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Vectorize queries event timestamp, truncated to start of minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Name of a Vectorize index *)
let index_name : (string, t) Selection.t =
  Field.scalar "indexName" "string" Field.(non_null named) Jsont.string

(** The type of Vectorize operation *)
let operation : (string, t) Selection.t =
  Field.scalar "operation" "string" Field.(non_null named) Jsont.string

(** Request status. One of \[2xx, 4xx, 5xx, unknown\] *)
let request_status : (string, t) Selection.t =
  Field.scalar "requestStatus" "string" Field.(non_null named) Jsont.string
