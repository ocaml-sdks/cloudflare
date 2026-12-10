(** The object type [AccountD1AnalyticsAdaptiveGroupsConfidence]. *)

open Graphql_select

type t = Types.account_d1_analytics_adaptive_groups_confidence

(** Number of requests to D1 processed, with confidence intervals *)
let count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "count" "Confidence" Field.(non_null named) sel

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number

(** The sum of values for a metric per dimension, with confidence intervals *)
let sum
    (sel :
      ( 'a,
        Types.account_d1_analytics_adaptive_groups_sum_confidence )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "sum" "AccountD1AnalyticsAdaptiveGroupsSumConfidence" Field.named
    sel
