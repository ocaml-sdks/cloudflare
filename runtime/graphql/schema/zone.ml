(** The object type [zone]. *)

open Graphql_select

type t = Types.zone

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
          (Jsont.list Zone_http_requests1d_groups_order_by.jsont)
          order_by;
      ]
    sel

let zone_tag : (string, t) Selection.t =
  Field.scalar "zoneTag" "string" Field.(non_null named) Jsont.string
