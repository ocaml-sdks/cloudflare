(** The object type [AccountContainersMetricsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_dimensions

include (
  struct
    let active : (int, t) Selection.t =
      Field.scalar "active" "uint8" Field.(non_null named) Jsont.int
  end :
    sig
      val active : (int, t) Selection.t
      [@@ocaml.deprecated "Filtered implicitly to <code>1</code>"]
      (** Whether the container is active or not *)
    end)

(** The application ID *)
let application_id : (string, t) Selection.t =
  Field.scalar "applicationId" "string" Field.(non_null named) Jsont.string

(** The date the metric was received *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the metric was received *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the metric was received, truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the metric was received, truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the metric was received, truncated to one hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the metric was received, truncated to one minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the metric was received, truncated to six hours *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

include (
  struct
    let deployment_id : (string, t) Selection.t =
      Field.scalar "deploymentId" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val deployment_id : (string, t) Selection.t
      [@@ocaml.deprecated "Replaced by instanceId"]
      (** The deployment ID *)
    end)

include (
  struct
    let durable_object_id : (string, t) Selection.t =
      Field.scalar "durableObjectId" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val durable_object_id : (string, t) Selection.t
      [@@ocaml.deprecated "Replaced by instanceId"]
      (** If set, this metric was emitted while assigned to a durable object *)
    end)

(** The ID of the container *)
let instance_id : (string, t) Selection.t =
  Field.scalar "instanceId" "string" Field.(non_null named) Jsont.string

(** Value of a specific container label. Requires the name argument. *)
let label ?name () : (string, t) Selection.t =
  Field.scalar "label" "string"
    Field.(non_null named)
    ~args:[ Field.opt "name" "string" Jsont.string name ]
    Jsont.string

(** Location *)
let location : (string, t) Selection.t =
  Field.scalar "location" "string" Field.(non_null named) Jsont.string

(** The placement ID *)
let placement_id : (string, t) Selection.t =
  Field.scalar "placementId" "string" Field.(non_null named) Jsont.string

include (
  struct
    let proc_type : (string, t) Selection.t =
      Field.scalar "procType" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val proc_type : (string, t) Selection.t
      [@@ocaml.deprecated "Filtered implicitly to <code>user</code>"]
      (** Process type *)
    end)

(** Region *)
let region : (string, t) Selection.t =
  Field.scalar "region" "string" Field.(non_null named) Jsont.string
