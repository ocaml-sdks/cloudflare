(** The object type [AccountContainersMetricsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_avg

(** Average container uptime, in milliseconds *)
let container_uptime : (float, t) Selection.t =
  Field.scalar "containerUptime" "float64" Field.(non_null named) Jsont.number

include (
  struct
    let cpu_load : (float, t) Selection.t =
      Field.scalar "cpuLoad" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilization or sum { cpuTimeSec }"]
      (** Average CPU load *)
    end)

(** Average CPU utilization *)
let cpu_utilization : (float, t) Selection.t =
  Field.scalar "cpuUtilization" "float64" Field.(non_null named) Jsont.number

(** Average GPU memory usage *)
let gpu_memory : (float, t) Selection.t =
  Field.scalar "gpuMemory" "float64" Field.(non_null named) Jsont.number

(** Average memory usage *)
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
      (** Average RX bandwidth *)
    end)

(** Average RX bandwidth in bps *)
let rx_bandwidth_bps : (float, t) Selection.t =
  Field.scalar "rxBandwidthBps" "float64" Field.(non_null named) Jsont.number

include (
  struct
    let tx_bandwidth : (float, t) Selection.t =
      Field.scalar "txBandwidth" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val tx_bandwidth : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBps"]
      (** Average TX bandwidth *)
    end)

(** Average TX bandwidth in bps *)
let tx_bandwidth_bps : (float, t) Selection.t =
  Field.scalar "txBandwidthBps" "float64" Field.(non_null named) Jsont.number
