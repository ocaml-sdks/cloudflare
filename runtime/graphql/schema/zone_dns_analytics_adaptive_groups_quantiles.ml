(** The object type [ZoneDnsAnalyticsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_quantiles

(** 25th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p25 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile processing time in microseconds (median), only counting
    where responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p50 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p75 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p90 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p95 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p99 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile processing time in microseconds, only counting where
    responseCached and responseStale are zero *)
let processing_time_us_not_cached_and_not_stale_p999 : (float, t) Selection.t =
  Field.scalar "processingTimeUsNotCachedAndNotStaleP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile processing time in microseconds *)
let processing_time_us_p25 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile processing time in microseconds (median) *)
let processing_time_us_p50 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile processing time in microseconds *)
let processing_time_us_p75 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile processing time in microseconds *)
let processing_time_us_p90 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile processing time in microseconds *)
let processing_time_us_p95 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile processing time in microseconds *)
let processing_time_us_p99 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile processing time in microseconds *)
let processing_time_us_p999 : (float, t) Selection.t =
  Field.scalar "processingTimeUsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p25 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile processing time in microseconds (median), only counting
    where responseStale is not zero *)
let processing_time_us_stale_p50 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p75 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p90 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p95 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p99 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile processing time in microseconds, only counting where
    responseStale is not zero *)
let processing_time_us_stale_p999 : (float, t) Selection.t =
  Field.scalar "processingTimeUsStaleP999" "float64"
    Field.(non_null named)
    Jsont.number
