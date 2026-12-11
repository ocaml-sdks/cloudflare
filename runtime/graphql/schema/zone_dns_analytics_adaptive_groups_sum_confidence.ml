(** The object type [ZoneDnsAnalyticsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let count_not_cached_and_not_stale (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "countNotCachedAndNotStale" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let count_stale (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "countStale" "Confidence" Field.(non_null named) sel
