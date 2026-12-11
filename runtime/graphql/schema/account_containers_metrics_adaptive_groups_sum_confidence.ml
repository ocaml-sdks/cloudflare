(** The object type [AccountContainersMetricsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let allocated_cpu (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "allocatedCpu" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let allocated_disk (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "allocatedDisk" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let allocated_memory (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "allocatedMemory" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let container_uptime (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "containerUptime" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let cpu_time_sec (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "cpuTimeSec" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rx_bytes (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "rxBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let tx_bytes (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "txBytes" "Confidence" Field.(non_null named) sel
