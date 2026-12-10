(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_max

(** Maximum request datetime *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Maximum response body size for one request - bytes *)
let response_body_size : (float, t) Selection.t =
  Field.scalar "responseBodySize" "float64" Field.(non_null named) Jsont.number

(** Maximum wall time for one request - microseconds *)
let wall_time : (float, t) Selection.t =
  Field.scalar "wallTime" "float64" Field.(non_null named) Jsont.number
