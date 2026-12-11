(** The object type [AccountContainersMetricsAdaptiveGroups].

    Metrics for Cloudchamber applications and deployments *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups

(** The average value of a metric per dimension *)
let avg
    (sel :
      ('a, Types.account_containers_metrics_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "AccountContainersMetricsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.account_containers_metrics_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence" "AccountContainersMetricsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Number of metrics received *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_containers_metrics_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountContainersMetricsAdaptiveGroupsDimensions"
    Field.named sel

(** Maximum value of a metric per dimension *)
let max
    (sel :
      ('a, Types.account_containers_metrics_adaptive_groups_max) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "max" "AccountContainersMetricsAdaptiveGroupsMax" Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ( 'a,
        Types.account_containers_metrics_adaptive_groups_quantiles )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountContainersMetricsAdaptiveGroupsQuantiles"
    Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ('a, Types.account_containers_metrics_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "AccountContainersMetricsAdaptiveGroupsSum" Field.named sel
