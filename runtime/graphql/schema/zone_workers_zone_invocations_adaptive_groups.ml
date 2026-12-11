(** The object type [ZoneWorkersZoneInvocationsAdaptiveGroups].

    Workers invocations with adaptive sampling *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups

(** The average of values for a metric per dimension *)
let avg
    (sel :
      ('a, Types.zone_workers_zone_invocations_adaptive_groups_avg) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "avg" "ZoneWorkersZoneInvocationsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.zone_workers_zone_invocations_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence" "ZoneWorkersZoneInvocationsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.zone_workers_zone_invocations_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "ZoneWorkersZoneInvocationsAdaptiveGroupsDimensions"
    Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ('a, Types.zone_workers_zone_invocations_adaptive_groups_sum) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "ZoneWorkersZoneInvocationsAdaptiveGroupsSum" Field.named sel
