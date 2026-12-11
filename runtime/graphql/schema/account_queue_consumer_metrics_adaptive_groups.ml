(** The object type [AccountQueueConsumerMetricsAdaptiveGroups].

    Beta. Queue consumer metrics with adaptive sampling. Inactive queues will
    not return data. *)

open Graphql_select

type t = Types.account_queue_consumer_metrics_adaptive_groups

(** The average value for a metric per dimension *)
let avg
    (sel :
      ('a, Types.account_queue_consumer_metrics_adaptive_groups_avg) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "avg" "AccountQueueConsumerMetricsAdaptiveGroupsAvg" Field.named sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_queue_consumer_metrics_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountQueueConsumerMetricsAdaptiveGroupsDimensions"
    Field.named sel
