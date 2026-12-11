(** The object type [ZoneHttpRequests1hGroups].

    Hourly rollups of request data *)

open Graphql_select

type t = Types.zone_http_requests1h_groups

(** The average value for a metric per dimension *)
let avg (sel : ('a, Types.zone_http_requests1h_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "ZoneHttpRequests1hGroupsAvg" Field.named sel

(** List of dimensions to group by *)
let dimensions
    (sel : ('a, Types.zone_http_requests1h_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "ZoneHttpRequests1hGroupsDimensions" Field.named sel

(** The sum of values for a metric per dimension *)
let sum (sel : ('a, Types.zone_http_requests1h_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "ZoneHttpRequests1hGroupsSum" Field.named sel

(** The number of unique values for a metric per dimension *)
let uniq (sel : ('a, Types.zone_http_requests1h_groups_uniq) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "uniq" "ZoneHttpRequests1hGroupsUniq" Field.named sel
