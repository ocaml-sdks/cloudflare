(** The object type [AccountWorkersSubrequestsAdaptiveGroups].

    Beta. Workers subrequests with adaptive sampling *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups

(** The average value used for sample interval *)
let avg
    (sel :
      ('a, Types.account_workers_subrequests_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "AccountWorkersSubrequestsAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.account_workers_subrequests_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence" "AccountWorkersSubrequestsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_workers_subrequests_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountWorkersSubrequestsAdaptiveGroupsDimensions"
    Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ( 'a,
        Types.account_workers_subrequests_adaptive_groups_quantiles )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountWorkersSubrequestsAdaptiveGroupsQuantiles"
    Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ('a, Types.account_workers_subrequests_adaptive_groups_sum) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "sum" "AccountWorkersSubrequestsAdaptiveGroupsSum" Field.named sel
