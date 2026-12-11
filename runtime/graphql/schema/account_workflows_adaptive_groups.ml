(** The object type [AccountWorkflowsAdaptiveGroups].

    Workflows analytics *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups

let avg (sel : ('a, Types.account_workflows_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "AccountWorkflowsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel : ('a, Types.account_workflows_adaptive_groups_confidence) Selection.t)
    : ('a, t) Selection.t =
  Field.obj "confidence" "AccountWorkflowsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Number of events(workflow invocations) per dimension *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel : ('a, Types.account_workflows_adaptive_groups_dimensions) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountWorkflowsAdaptiveGroupsDimensions" Field.named
    sel

let sum (sel : ('a, Types.account_workflows_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "AccountWorkflowsAdaptiveGroupsSum" Field.named sel
