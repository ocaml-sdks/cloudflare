(** The object type [AccountWorkersInvocationsAdaptive].

    Beta. Workers invocations with adaptive sampling *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive

(** The average value used for sample interval *)
let avg (sel : ('a, Types.account_workers_invocations_adaptive_avg) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "avg" "AccountWorkersInvocationsAdaptiveAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ('a, Types.account_workers_invocations_adaptive_confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "confidence" "AccountWorkersInvocationsAdaptiveConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_workers_invocations_adaptive_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountWorkersInvocationsAdaptiveDimensions"
    Field.named sel

(** The max value for a metric *)
let max (sel : ('a, Types.account_workers_invocations_adaptive_max) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "max" "AccountWorkersInvocationsAdaptiveMax" Field.named sel

(** The min value for a metric *)
let min (sel : ('a, Types.account_workers_invocations_adaptive_min) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "min" "AccountWorkersInvocationsAdaptiveMin" Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ('a, Types.account_workers_invocations_adaptive_quantiles) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountWorkersInvocationsAdaptiveQuantiles" Field.named
    sel

(** The sum of values for a metric per dimension *)
let sum (sel : ('a, Types.account_workers_invocations_adaptive_sum) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "AccountWorkersInvocationsAdaptiveSum" Field.named sel
