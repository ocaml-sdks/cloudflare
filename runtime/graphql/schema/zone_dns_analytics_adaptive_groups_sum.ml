(** The object type [ZoneDnsAnalyticsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_sum

(** Number of queries where responseCached and responseStale are zero *)
let count_not_cached_and_not_stale : (int64, t) Selection.t =
  Field.scalar "countNotCachedAndNotStale" "uint64"
    Field.(non_null named)
    Scalar.int

(** Number of queries where responseStale is not zero *)
let count_stale : (int64, t) Selection.t =
  Field.scalar "countStale" "uint64" Field.(non_null named) Scalar.int
