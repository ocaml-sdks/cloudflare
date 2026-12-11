(** The object type [zone]. *)

open Graphql_select

type t = Types.zone

(** Analytics data for DNS queries *)
let dns_analytics_adaptive_groups
    ~(filter : Types.zone_dns_analytics_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.zone_dns_analytics_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "dnsAnalyticsAdaptiveGroups" "ZoneDnsAnalyticsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneDnsAnalyticsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Beta. Aggregated email routing logs with adaptive sampling *)
let email_routing_adaptive_groups
    ~(filter : Types.zone_email_routing_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.zone_email_routing_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "emailRoutingAdaptiveGroups" "ZoneEmailRoutingAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneEmailRoutingAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneEmailRoutingAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Raw Firewall events with adaptive sampling *)
let firewall_events_adaptive
    ~(filter : Types.zone_firewall_events_adaptive_filter_input_object) ~limit
    ?order_by (sel : ('a, Types.zone_firewall_events_adaptive) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "firewallEventsAdaptive" "ZoneFirewallEventsAdaptive"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneFirewallEventsAdaptiveFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneFirewallEventsAdaptiveOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Daily rollups of request data *)
let http_requests1d_groups
    ~(filter : Types.zone_http_requests1d_groups_filter_input_object) ~limit
    ?order_by (sel : ('a, Types.zone_http_requests1d_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "httpRequests1dGroups" "ZoneHttpRequests1dGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneHttpRequests1dGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneHttpRequests1dGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Hourly rollups of request data *)
let http_requests1h_groups
    ~(filter : Types.zone_http_requests1h_groups_filter_input_object) ~limit
    ?order_by (sel : ('a, Types.zone_http_requests1h_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "httpRequests1hGroups" "ZoneHttpRequests1hGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneHttpRequests1hGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneHttpRequests1hGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Aggregated HTTP requests data with adaptive sampling *)
let http_requests_adaptive_groups
    ~(filter : Types.zone_http_requests_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.zone_http_requests_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "httpRequestsAdaptiveGroups" "ZoneHttpRequestsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "ZoneHttpRequestsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneHttpRequestsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Workers invocations with adaptive sampling *)
let workers_zone_invocations_adaptive_groups
    ~(filter :
       Types.zone_workers_zone_invocations_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ('a, Types.zone_workers_zone_invocations_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "workersZoneInvocationsAdaptiveGroups"
    "ZoneWorkersZoneInvocationsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

let zone_tag : (string, t) Selection.t =
  Field.scalar "zoneTag" "string" Field.(non_null named) Jsont.string
