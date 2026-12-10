(** The object type [AccountR2OperationsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_dimensions

(** Status of the R2 operation *)
let action_status : (string, t) Selection.t =
  Field.scalar "actionStatus" "string" Field.(non_null named) Jsont.string

(** The name of the R2 operation *)
let action_type : (string, t) Selection.t =
  Field.scalar "actionType" "string" Field.(non_null named) Jsont.string

(** The name of the R2 bucket, if applicable to this request *)
let bucket_name : (string, t) Selection.t =
  Field.scalar "bucketName" "string" Field.(non_null named) Jsont.string

(** Request timestamp, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request timestamp *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Request timestamp, truncated to start of fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Request timestamp, truncated to start of five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Request timestamp, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Request timestamp, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The region from which the request originated (WNAM, ENAM, WEUR, EEUR, APAC,
    SAM, OC, AFR, ME) *)
let eyeball_region : (string, t) Selection.t =
  Field.scalar "eyeballRegion" "string" Field.(non_null named) Jsont.string

(** The name of the R2 object, if applicable to this request *)
let object_name : (string, t) Selection.t =
  Field.scalar "objectName" "string" Field.(non_null named) Jsont.string

(** HTTP status code returned by R2 *)
let response_status_code : (int, t) Selection.t =
  Field.scalar "responseStatusCode" "uint16" Field.(non_null named) Jsont.int

(** The storage class that applies to this request *)
let storage_class : (string, t) Selection.t =
  Field.scalar "storageClass" "string" Field.(non_null named) Jsont.string

(** Beta. Value of a specific resource tag on the bucket. Returns an empty
    string when the tag is absent or its value is empty. Requires the name
    argument. *)
let tag ?name () : (string, t) Selection.t =
  Field.scalar "tag" "string"
    Field.(non_null named)
    ~args:[ Field.opt "name" "string" Jsont.string name ]
    Jsont.string
