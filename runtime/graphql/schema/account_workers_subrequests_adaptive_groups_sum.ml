(** The object type [AccountWorkersSubrequestsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_sum

(** Workers fetch request body size in bytes *)
let request_body_size : (int64, t) Selection.t =
  Field.scalar "requestBodySize" "uint64" Field.(non_null named) Scalar.int

(** Workers fetch request body size in bytes where the request was not cached *)
let request_body_size_uncached : (int64, t) Selection.t =
  Field.scalar "requestBodySizeUncached" "uint64"
    Field.(non_null named)
    Scalar.int

(** Workers fetch response body size in bytes *)
let response_body_size : (int64, t) Selection.t =
  Field.scalar "responseBodySize" "uint64" Field.(non_null named) Scalar.int

(** Number of subrequests *)
let subrequests : (int64, t) Selection.t =
  Field.scalar "subrequests" "uint64" Field.(non_null named) Scalar.int

(** Sum of time to response in us *)
let time_to_response_drained_us : (int64, t) Selection.t =
  Field.scalar "timeToResponseDrainedUs" "uint64"
    Field.(non_null named)
    Scalar.int

(** Sum of time to response in us *)
let time_to_response_us : (int64, t) Selection.t =
  Field.scalar "timeToResponseUs" "uint64" Field.(non_null named) Scalar.int
