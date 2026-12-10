(** The object type [AccountDurableObjectsInvocationsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups_avg

(** Average sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
