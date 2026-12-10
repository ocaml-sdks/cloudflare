(** The object type [AccountWorkersInvocationsAdaptiveAvg]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_avg

let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
