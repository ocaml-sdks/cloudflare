(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsMin]. *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_min

(** Minimum response body size for one request - bytes *)
let response_body_size : (float, t) Selection.t =
  Field.scalar "responseBodySize" "float64" Field.(non_null named) Jsont.number

(** Minimum wall time for one request - microseconds *)
let wall_time : (float, t) Selection.t =
  Field.scalar "wallTime" "float64" Field.(non_null named) Jsont.number
