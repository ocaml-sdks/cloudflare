(** The object type [AccountWorkersSubrequestsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let request_body_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "requestBodySize" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let request_body_size_uncached (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "requestBodySizeUncached" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let response_body_size (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "responseBodySize" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let subrequests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "subrequests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let time_to_response_drained_us (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "timeToResponseDrainedUs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let time_to_response_us (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "timeToResponseUs" "Confidence" Field.(non_null named) sel
