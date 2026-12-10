(** The object type [ZoneHttpRequests1dGroups].

    Daily rollups of request data *)

open Graphql_select

type t = Types.zone_http_requests1d_groups

(** The average value for a metric per dimension *)
let avg (sel : ('a, Types.zone_http_requests1d_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "ZoneHttpRequests1dGroupsAvg" Field.named sel

(** List of dimensions to group by *)
let dimensions
    (sel : ('a, Types.zone_http_requests1d_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "ZoneHttpRequests1dGroupsDimensions" Field.named sel

(** The sum of values for a metric per dimension *)
let sum (sel : ('a, Types.zone_http_requests1d_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "ZoneHttpRequests1dGroupsSum" Field.named sel

(** The number of unique values for a metric per dimension *)
let uniq (sel : ('a, Types.zone_http_requests1d_groups_uniq) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "uniq" "ZoneHttpRequests1dGroupsUniq" Field.named sel
