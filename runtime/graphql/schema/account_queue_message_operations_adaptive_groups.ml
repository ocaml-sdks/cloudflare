(** The object type [AccountQueueMessageOperationsAdaptiveGroups].

    Beta. Queue message operation data with adaptive sampling *)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups

(** The average value for a metric per dimension *)
let avg
    (sel :
      ( 'a,
        Types.account_queue_message_operations_adaptive_groups_avg )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "avg" "AccountQueueMessageOperationsAdaptiveGroupsAvg" Field.named
    sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.account_queue_message_operations_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence" "AccountQueueMessageOperationsAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Number of Message Operations *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_queue_message_operations_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountQueueMessageOperationsAdaptiveGroupsDimensions"
    Field.named sel

(** The max of values for a metric per dimension *)
let max
    (sel :
      ( 'a,
        Types.account_queue_message_operations_adaptive_groups_max )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "max" "AccountQueueMessageOperationsAdaptiveGroupsMax" Field.named
    sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ( 'a,
        Types.account_queue_message_operations_adaptive_groups_sum )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "sum" "AccountQueueMessageOperationsAdaptiveGroupsSum" Field.named
    sel
