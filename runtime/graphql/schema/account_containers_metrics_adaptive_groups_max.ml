(** The object type [AccountContainersMetricsAdaptiveGroupsMax]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_max

(** Maximum container uptime, in milliseconds *)
let container_uptime : (int64, t) Selection.t =
  Field.scalar "containerUptime" "int64" Field.(non_null named) Scalar.int

include (
  struct
    let cpu_load : (float, t) Selection.t =
      Field.scalar "cpuLoad" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load : (float, t) Selection.t
      [@@ocaml.deprecated
        "Replaced by max { cpuUtilization } or sum { cpuTimeSec }"]
      (** Maximum CPU load *)
    end)

(** Maximum CPU utilization *)
let cpu_utilization : (float, t) Selection.t =
  Field.scalar "cpuUtilization" "float64" Field.(non_null named) Jsont.number

(** Total disk space available, in bytes *)
let disk_available : (int64, t) Selection.t =
  Field.scalar "diskAvailable" "uint64" Field.(non_null named) Scalar.int

(** Disk usage, in bytes *)
let disk_usage : (int64, t) Selection.t =
  Field.scalar "diskUsage" "uint64" Field.(non_null named) Scalar.int

(** Disk usage as a percentage of total disk space *)
let disk_usage_percentage : (float, t) Selection.t =
  Field.scalar "diskUsagePercentage" "float64"
    Field.(non_null named)
    Jsont.number

(** Maximum GPU memory usage *)
let gpu_memory : (float, t) Selection.t =
  Field.scalar "gpuMemory" "float64" Field.(non_null named) Jsont.number

(** Maximum memory usage *)
let memory : (float, t) Selection.t =
  Field.scalar "memory" "float64" Field.(non_null named) Jsont.number

include (
  struct
    let rx_bandwidth : (float, t) Selection.t =
      Field.scalar "rxBandwidth" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val rx_bandwidth : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBps"]
      (** Maximum RX bandwidth *)
    end)

(** Maximum RX bandwidth *)
let rx_bandwidth_bps : (float, t) Selection.t =
  Field.scalar "rxBandwidthBps" "float64" Field.(non_null named) Jsont.number

include (
  struct
    let rx_bytes : (int64, t) Selection.t =
      Field.scalar "rxBytes" "uint64" Field.(non_null named) Scalar.int
  end :
    sig
      val rx_bytes : (int64, t) Selection.t
      [@@ocaml.deprecated "Replaced by sum { rxBytes }"]
      (** Total bytes received *)
    end)

include (
  struct
    let tx_bandwidth : (float, t) Selection.t =
      Field.scalar "txBandwidth" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val tx_bandwidth : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBps"]
      (** Maximum TX bandwidth *)
    end)

(** Maximum TX bandwidth *)
let tx_bandwidth_bps : (float, t) Selection.t =
  Field.scalar "txBandwidthBps" "float64" Field.(non_null named) Jsont.number

include (
  struct
    let tx_bytes : (int64, t) Selection.t =
      Field.scalar "txBytes" "uint64" Field.(non_null named) Scalar.int
  end :
    sig
      val tx_bytes : (int64, t) Selection.t
      [@@ocaml.deprecated "Replaced by sum { txBytes }"]
      (** Total bytes transmitted *)
    end)
