(** The object type [AccountKvOperationsAdaptiveGroups].

    KV operations data with adaptive sampling *)

open Graphql_select

type t = Types.account_kv_operations_adaptive_groups

(** The average value for a metric per dimension *)
let avg
    (sel : ('a, Types.account_kv_operations_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "AccountKvOperationsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.account_kv_operations_adaptive_groups_confidence) Selection.t)
    : ('a, t) Selection.t =
  Field.obj "confidence" "AccountKvOperationsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Number of requests *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_kv_operations_adaptive_groups_dimensions) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountKvOperationsAdaptiveGroupsDimensions"
    Field.named sel

(** The max of values for a metric per dimension *)
let max
    (sel : ('a, Types.account_kv_operations_adaptive_groups_max) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "max" "AccountKvOperationsAdaptiveGroupsMax" Field.named sel

(** The min of values for a metric per dimension *)
let min
    (sel : ('a, Types.account_kv_operations_adaptive_groups_min) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "min" "AccountKvOperationsAdaptiveGroupsMin" Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ('a, Types.account_kv_operations_adaptive_groups_quantiles) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountKvOperationsAdaptiveGroupsQuantiles" Field.named
    sel

(** The sum of values for a metric per dimension *)
let sum
    (sel : ('a, Types.account_kv_operations_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "AccountKvOperationsAdaptiveGroupsSum" Field.named sel
