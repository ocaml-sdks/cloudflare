(** The object type [zone]. *)

open Graphql_select

type t = Types.zone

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

let zone_tag : (string, t) Selection.t =
  Field.scalar "zoneTag" "string" Field.(non_null named) Jsont.string
