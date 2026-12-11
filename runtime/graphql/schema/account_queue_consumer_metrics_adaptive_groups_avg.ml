(** The object type [AccountQueueConsumerMetricsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_queue_consumer_metrics_adaptive_groups_avg

(** The average concurrency of the queue *)
let concurrency : (float, t) Selection.t =
  Field.scalar "concurrency" "float64" Field.(non_null named) Jsont.number

(** The average value used for sample interval *)
let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
