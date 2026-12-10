(** The object type [AccountDurableObjectsInvocationsAdaptiveGroups].

    Durable Objects invocations with adaptive sampling *)

open Graphql_select

type t = Types.account_durable_objects_invocations_adaptive_groups

(** The average value for a metric *)
let avg
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_avg )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "avg" "AccountDurableObjectsInvocationsAdaptiveGroupsAvg"
    Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence"
    "AccountDurableObjectsInvocationsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions"
    "AccountDurableObjectsInvocationsAdaptiveGroupsDimensions" Field.named sel

(** The max value for a metric *)
let max
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_max )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "max" "AccountDurableObjectsInvocationsAdaptiveGroupsMax"
    Field.named sel

(** The min value for a metric *)
let min
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_min )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "min" "AccountDurableObjectsInvocationsAdaptiveGroupsMin"
    Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_quantiles )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "quantiles"
    "AccountDurableObjectsInvocationsAdaptiveGroupsQuantiles" Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups_sum )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "sum" "AccountDurableObjectsInvocationsAdaptiveGroupsSum"
    Field.named sel
