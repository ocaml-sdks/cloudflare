(** The object type [AccountContainersMetricsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_sum

(** Sum of allocated vCPU in vCPU-seconds *)
let allocated_cpu : (float, t) Selection.t =
  Field.scalar "allocatedCpu" "float64" Field.(non_null named) Jsont.number

(** Sum of allocated disk in byte-seconds *)
let allocated_disk : (float, t) Selection.t =
  Field.scalar "allocatedDisk" "float64" Field.(non_null named) Jsont.number

(** Sum of allocated memory in byte-seconds *)
let allocated_memory : (float, t) Selection.t =
  Field.scalar "allocatedMemory" "float64" Field.(non_null named) Jsont.number

(** Total container uptime, in milliseconds *)
let container_uptime : (float, t) Selection.t =
  Field.scalar "containerUptime" "float64" Field.(non_null named) Jsont.number

(** Sum of CPU time in seconds *)
let cpu_time_sec : (float, t) Selection.t =
  Field.scalar "cpuTimeSec" "float64" Field.(non_null named) Jsont.number

(** Sum of bytes received *)
let rx_bytes : (int64, t) Selection.t =
  Field.scalar "rxBytes" "uint64" Field.(non_null named) Scalar.int

(** Sum of bytes transmitted *)
let tx_bytes : (int64, t) Selection.t =
  Field.scalar "txBytes" "uint64" Field.(non_null named) Scalar.int
