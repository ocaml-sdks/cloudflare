(** The object type [ZoneDnsAnalyticsAdaptiveGroups].

    Analytics data for DNS queries *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups

(** Average of a metric per dimension *)
let avg (sel : ('a, Types.zone_dns_analytics_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "ZoneDnsAnalyticsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.zone_dns_analytics_adaptive_groups_confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "confidence" "ZoneDnsAnalyticsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Number of queries per dimension *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.zone_dns_analytics_adaptive_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "ZoneDnsAnalyticsAdaptiveGroupsDimensions" Field.named
    sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel : ('a, Types.zone_dns_analytics_adaptive_groups_quantiles) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "quantiles" "ZoneDnsAnalyticsAdaptiveGroupsQuantiles" Field.named
    sel

(** The sum of values for a metric per dimension *)
let sum (sel : ('a, Types.zone_dns_analytics_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "ZoneDnsAnalyticsAdaptiveGroupsSum" Field.named sel
