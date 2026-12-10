(** The object type [AccountR2StorageAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_r2_storage_adaptive_groups_dimensions

(** The name of the R2 bucket, if applicable to this request *)
let bucket_name : (string, t) Selection.t =
  Field.scalar "bucketName" "string" Field.(non_null named) Jsont.string

(** Storage sample timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Storage sample timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Storage sample timestamp, truncated to start of fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Storage sample timestamp, truncated to start of five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Storage sample timestamp, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Storage sample timestamp, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The storage class that applies to this request *)
let storage_class : (string, t) Selection.t =
  Field.scalar "storageClass" "string" Field.(non_null named) Jsont.string

(** Beta. Value of a specific resource tag on the bucket when the storage
    snapshot was recorded. Returns an empty string when the tag is absent or its
    value is empty. Requires the name argument. Grouping by tag without
    bucketName adds the Standard and Infrequent Access maxima for each group.
    Those maxima can come from different buckets; the result is not a total
    across buckets. *)
let tag ?name () : (string, t) Selection.t =
  Field.scalar "tag" "string"
    Field.(non_null named)
    ~args:[ Field.opt "name" "string" Jsont.string name ]
    Jsont.string
