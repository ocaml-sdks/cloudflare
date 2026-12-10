(** The object type
    [AccountDurableObjectsInvocationsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t =
  Types.account_durable_objects_invocations_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let errors (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "errors" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_body_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseBodySize" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let wall_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "wallTime" "Confidence" Field.(non_null named) sel
