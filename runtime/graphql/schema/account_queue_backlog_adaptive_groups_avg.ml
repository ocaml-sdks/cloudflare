(** The object type [AccountQueueBacklogAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_queue_backlog_adaptive_groups_avg

(** The average size of the backlog in bytes for sample interval *)
let bytes : (int64, t) Selection.t =
  Field.scalar "bytes" "uint64" Field.(non_null named) Scalar.int

(** The average number of messages in the backlog for sample interval *)
let messages : (int64, t) Selection.t =
  Field.scalar "messages" "uint64" Field.(non_null named) Scalar.int

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
