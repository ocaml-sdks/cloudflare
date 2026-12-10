(** The object type [ZoneHttpRequestsAdaptiveGroups].

    Aggregated HTTP requests data with adaptive sampling *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups

(** The average value used for sample interval *)
let avg (sel : ('a, Types.zone_http_requests_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "ZoneHttpRequestsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.zone_http_requests_adaptive_groups_confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "confidence" "ZoneHttpRequestsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** The number of values for a metric per dimension *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.zone_http_requests_adaptive_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "ZoneHttpRequestsAdaptiveGroupsDimensions" Field.named
    sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel : ('a, Types.zone_http_requests_adaptive_groups_quantiles) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "quantiles" "ZoneHttpRequestsAdaptiveGroupsQuantiles" Field.named
    sel

(** The ratio of a range of status codes, between 0 and 1 *)
let ratio
    (sel : ('a, Types.zone_http_requests_adaptive_groups_ratio) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "ratio" "ZoneHttpRequestsAdaptiveGroupsRatio" Field.named sel

(** The sum of values for a metric per dimension *)
let sum (sel : ('a, Types.zone_http_requests_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "ZoneHttpRequestsAdaptiveGroupsSum" Field.named sel
