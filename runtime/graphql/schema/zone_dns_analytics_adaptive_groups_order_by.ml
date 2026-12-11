(** The enum [ZoneDnsAnalyticsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_order_by

let avg_processing_time_us_not_cached_and_not_stale :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_processingTimeUsNotCachedAndNotStale"

let avg_processing_time_us_stale :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_processingTimeUsStale"

let avg_processing_time_us :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_processingTimeUs"

let avg_sample_interval :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let colo_name : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "coloName"

let count : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_half_of_hour :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHalfOfHour"

let datetime_hour : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let destination_ip : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "destinationIP"

let destination_ip_2 : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "destinationIp"

let instance_code : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "instanceCode"

let ip_version : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ipVersion"

let protocol : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "protocol"

let quantiles_processing_time_us_not_cached_and_not_stale_p25 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP25"

let quantiles_processing_time_us_not_cached_and_not_stale_p50 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP50"

let quantiles_processing_time_us_not_cached_and_not_stale_p75 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP75"

let quantiles_processing_time_us_not_cached_and_not_stale_p90 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP90"

let quantiles_processing_time_us_not_cached_and_not_stale_p95 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP95"

let quantiles_processing_time_us_not_cached_and_not_stale_p999 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP999"

let quantiles_processing_time_us_not_cached_and_not_stale_p99 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsNotCachedAndNotStaleP99"

let quantiles_processing_time_us_p25 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP25"

let quantiles_processing_time_us_p50 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP50"

let quantiles_processing_time_us_p75 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP75"

let quantiles_processing_time_us_p90 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP90"

let quantiles_processing_time_us_p95 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP95"

let quantiles_processing_time_us_p999 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP999"

let quantiles_processing_time_us_p99 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsP99"

let quantiles_processing_time_us_stale_p25 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP25"

let quantiles_processing_time_us_stale_p50 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP50"

let quantiles_processing_time_us_stale_p75 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP75"

let quantiles_processing_time_us_stale_p90 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP90"

let quantiles_processing_time_us_stale_p95 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP95"

let quantiles_processing_time_us_stale_p999 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP999"

let quantiles_processing_time_us_stale_p99 :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_processingTimeUsStaleP99"

let query_name : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "queryName"

let query_size_bucket : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "querySizeBucket"

let query_type : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "queryType"

let response_cached : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseCached"

let response_code : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseCode"

let response_size_bucket :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseSizeBucket"

let response_stale : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "responseStale"

let source_ip : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sourceIP"

let source_ip_2 : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sourceIp"

let sum_count_not_cached_and_not_stale :
    [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_countNotCachedAndNotStale"

let sum_count_stale : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_countStale"

let upstream_ip : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "upstreamIP"

let upstream_ip_2 : [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "upstreamIp"
