(** The object type [AccountWorkflowsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_avg

(** Average CPU time per dimension *)
let cpu_time : (float, t) Selection.t =
  Field.scalar "cpuTime" "float32" Field.(non_null named) Jsont.number

(** Average wall time per dimension *)
let wall_time : (float, t) Selection.t =
  Field.scalar "wallTime" "float32" Field.(non_null named) Jsont.number
