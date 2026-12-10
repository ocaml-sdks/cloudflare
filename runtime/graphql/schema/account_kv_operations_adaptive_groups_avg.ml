(** The object type [AccountKvOperationsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups_avg

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
