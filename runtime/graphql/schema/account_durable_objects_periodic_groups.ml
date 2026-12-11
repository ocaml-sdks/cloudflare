(** The object type [AccountDurableObjectsPeriodicGroups].

    Durable Objects periodic metrics *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups

(** The average value for a metric *)
let avg
    (sel : ('a, Types.account_durable_objects_periodic_groups_avg) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "avg" "AccountDurableObjectsPeriodicGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.account_durable_objects_periodic_groups_confidence) Selection.t)
    : ('a, t) Selection.t =
  Field.obj "confidence" "AccountDurableObjectsPeriodicGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Count of periodic metric events *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_durable_objects_periodic_groups_dimensions) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountDurableObjectsPeriodicGroupsDimensions"
    Field.named sel

(** The max value for a metric *)
let max
    (sel : ('a, Types.account_durable_objects_periodic_groups_max) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "max" "AccountDurableObjectsPeriodicGroupsMax" Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ('a, Types.account_durable_objects_periodic_groups_quantiles) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountDurableObjectsPeriodicGroupsQuantiles"
    Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel : ('a, Types.account_durable_objects_periodic_groups_sum) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "AccountDurableObjectsPeriodicGroupsSum" Field.named sel
