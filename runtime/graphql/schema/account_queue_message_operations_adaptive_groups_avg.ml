(** The object type [AccountQueueMessageOperationsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_queue_message_operations_adaptive_groups_avg

(** The average time in milliseconds between when the message was written to the
    queue and the current operation over the sample interval. Will always be 0
    for WriteMessage operations. *)
let lag_time : (int64, t) Selection.t =
  Field.scalar "lagTime" "uint64" Field.(non_null named) Scalar.int

(** The average number of retries per message operation. A retry occurs after an
    unsucessful delivery, if the queue is configured to retry failed attempts.
    Only applicable to ReadMessage and DeleteMessage operations. Will always be
    0 for WriteMessage operations. *)
let retry_count : (int64, t) Selection.t =
  Field.scalar "retryCount" "uint32" Field.(non_null named) Scalar.int

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
