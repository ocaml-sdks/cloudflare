(** The object type [AccountVectorizeV2StorageAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_vectorize_v2_storage_adaptive_groups_dimensions

(** Vectorize storage event timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Vectorize storage event timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Vectorize storage event timestamp, truncated to start of hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Vectorize storage event timestamp, truncated to start of minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Name of a Vectorize index *)
let index_name : (string, t) Selection.t =
  Field.scalar "indexName" "string" Field.(non_null named) Jsont.string
