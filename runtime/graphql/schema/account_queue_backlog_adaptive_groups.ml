(** The object type [AccountQueueBacklogAdaptiveGroups].

    Beta. Queue backlog data with adaptive sampling. Queues that are not being
    written to, or read from, will not return data, even if they have a backlog.
*)

open Graphql_select

type t = Types.account_queue_backlog_adaptive_groups

(** The average value for a metric per dimension *)
let avg
    (sel : ('a, Types.account_queue_backlog_adaptive_groups_avg) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "avg" "AccountQueueBacklogAdaptiveGroupsAvg" Field.named sel

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_queue_backlog_adaptive_groups_dimensions) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountQueueBacklogAdaptiveGroupsDimensions"
    Field.named sel
