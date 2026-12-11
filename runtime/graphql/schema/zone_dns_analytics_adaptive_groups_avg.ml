(** The object type [ZoneDnsAnalyticsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_avg

(** Average processing time in microseconds *)
let processing_time_us : (float, t) Selection.t =
  Field.scalar "processingTimeUs" "float64" Field.(non_null named) Jsont.number

(** Average processing time in microseconds, only counting where responseCached
    and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStale" "float64"
    Field.(non_null named)
    Jsont.number

(** Average processing time in microseconds, only counting where responseStale
    is not zero *)
let processing_time_us_stale : (float, t) Selection.t =
  Field.scalar "processingTimeUsStale" "float64"
    Field.(non_null named)
    Jsont.number

(** Average sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
