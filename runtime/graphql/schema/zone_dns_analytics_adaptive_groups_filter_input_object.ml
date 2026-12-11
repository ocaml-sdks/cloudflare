(** The input object [ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] Filter.condition list ->
    t =
  Filter.make

let colo_name :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloName" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_half_of_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHalfOfHour" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let destination_ip :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "destinationIP" Jsont.string

let destination_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "destinationIp" Jsont.string

let ip_version :
    ( int,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "ipVersion" Jsont.int

let protocol :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "protocol" Jsont.string

let query_name :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "queryName" Jsont.string

let query_size_bucket :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "querySizeBucket" Jsont.string

let query_type :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "queryType" Jsont.string

let response_cached :
    ( int,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "responseCached" Jsont.int

let response_code :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "responseCode" Jsont.string

let response_size_bucket :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "responseSizeBucket" Jsont.string

let response_stale :
    ( int,
      Filter.ordered,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "responseStale" Jsont.int

let source_ip :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sourceIP" Jsont.string

let source_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sourceIp" Jsont.string

let upstream_ip :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "upstreamIP" Jsont.string

let upstream_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "upstreamIp" Jsont.string
