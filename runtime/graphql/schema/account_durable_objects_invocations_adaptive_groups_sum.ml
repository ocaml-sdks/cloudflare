(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_sum

(** Sum of errors *)
let errors : (int64, t) Selection.t =
  Field.scalar "errors" "uint64" Field.(non_null named) Scalar.int

(** Sum of requests *)
let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

(** Sum of response body sizes *)
let response_body_size : (int64, t) Selection.t =
  Field.scalar "responseBodySize" "uint64" Field.(non_null named) Scalar.int

(** Sum of wall time *)
let wall_time : (int64, t) Selection.t =
  Field.scalar "wallTime" "uint64" Field.(non_null named) Scalar.int
