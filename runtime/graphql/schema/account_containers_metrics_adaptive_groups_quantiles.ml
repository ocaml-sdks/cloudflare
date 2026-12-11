(** The object type [AccountContainersMetricsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_quantiles

(** Container uptime (25th percentile), in milliseconds *)
let container_uptime_p25 : (float, t) Selection.t =
  Field.scalar "containerUptimeP25" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (50th percentile), in milliseconds *)
let container_uptime_p50 : (float, t) Selection.t =
  Field.scalar "containerUptimeP50" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (75th percentile), in milliseconds *)
let container_uptime_p75 : (float, t) Selection.t =
  Field.scalar "containerUptimeP75" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (90th percentile), in milliseconds *)
let container_uptime_p90 : (float, t) Selection.t =
  Field.scalar "containerUptimeP90" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (95th percentile), in milliseconds *)
let container_uptime_p95 : (float, t) Selection.t =
  Field.scalar "containerUptimeP95" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (99th percentile), in milliseconds *)
let container_uptime_p99 : (float, t) Selection.t =
  Field.scalar "containerUptimeP99" "float64"
    Field.(non_null named)
    Jsont.number

(** Container uptime (99.9th percentile), in milliseconds *)
let container_uptime_p999 : (float, t) Selection.t =
  Field.scalar "containerUptimeP999" "float64"
    Field.(non_null named)
    Jsont.number

include (
  struct
    let cpu_load_p25 : (float, t) Selection.t =
      Field.scalar "cpuLoadP25" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p25 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP25"]
      (** CPU load (25th percentile) *)
    end)

include (
  struct
    let cpu_load_p50 : (float, t) Selection.t =
      Field.scalar "cpuLoadP50" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p50 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP50"]
      (** CPU load (50th percentile) *)
    end)

include (
  struct
    let cpu_load_p75 : (float, t) Selection.t =
      Field.scalar "cpuLoadP75" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p75 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP75"]
      (** CPU load (75th percentile) *)
    end)

include (
  struct
    let cpu_load_p90 : (float, t) Selection.t =
      Field.scalar "cpuLoadP90" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p90 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP90"]
      (** CPU load (90th percentile) *)
    end)

include (
  struct
    let cpu_load_p95 : (float, t) Selection.t =
      Field.scalar "cpuLoadP95" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p95 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP95"]
      (** CPU load (95th percentile) *)
    end)

include (
  struct
    let cpu_load_p99 : (float, t) Selection.t =
      Field.scalar "cpuLoadP99" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p99 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP99"]
      (** CPU load (99th percentile) *)
    end)

include (
  struct
    let cpu_load_p999 : (float, t) Selection.t =
      Field.scalar "cpuLoadP999" "float64" Field.(non_null named) Jsont.number
  end :
    sig
      val cpu_load_p999 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by cpuUtilizationP999"]
      (** CPU load (99.9th percentile) *)
    end)

(** CPU utilization (25th percentile) *)
let cpu_utilization_p25 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP25" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (50th percentile) *)
let cpu_utilization_p50 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP50" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (75th percentile) *)
let cpu_utilization_p75 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP75" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (90th percentile) *)
let cpu_utilization_p90 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP90" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (95th percentile) *)
let cpu_utilization_p95 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP95" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (99th percentile) *)
let cpu_utilization_p99 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP99" "float64" Field.(non_null named) Jsont.number

(** CPU utilization (99.9th percentile) *)
let cpu_utilization_p999 : (float, t) Selection.t =
  Field.scalar "cpuUtilizationP999" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage in bytes (25th percentile) *)
let disk_usage_p25 : (float, t) Selection.t =
  Field.scalar "diskUsageP25" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (50th percentile) *)
let disk_usage_p50 : (float, t) Selection.t =
  Field.scalar "diskUsageP50" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (75th percentile) *)
let disk_usage_p75 : (float, t) Selection.t =
  Field.scalar "diskUsageP75" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (90th percentile) *)
let disk_usage_p90 : (float, t) Selection.t =
  Field.scalar "diskUsageP90" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (95th percentile) *)
let disk_usage_p95 : (float, t) Selection.t =
  Field.scalar "diskUsageP95" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (99th percentile) *)
let disk_usage_p99 : (float, t) Selection.t =
  Field.scalar "diskUsageP99" "float64" Field.(non_null named) Jsont.number

(** Disk usage in bytes (99.9th percentile) *)
let disk_usage_p999 : (float, t) Selection.t =
  Field.scalar "diskUsageP999" "float64" Field.(non_null named) Jsont.number

(** Disk usage as a percentage of total disk space (25th percentile) *)
let disk_usage_percentage_p25 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP25" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (50th percentile) *)
let disk_usage_percentage_p50 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP50" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (75th percentile) *)
let disk_usage_percentage_p75 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP75" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (90th percentile) *)
let disk_usage_percentage_p90 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP90" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (95th percentile) *)
let disk_usage_percentage_p95 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP95" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (99th percentile) *)
let disk_usage_percentage_p99 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP99" "float64"
    Field.(non_null named)
    Jsont.number

(** Disk usage as a percentage of total disk space (99.9th percentile) *)
let disk_usage_percentage_p999 : (float, t) Selection.t =
  Field.scalar "diskUsagePercentageP999" "float64"
    Field.(non_null named)
    Jsont.number

(** GPU memory usage (25th percentile) *)
let gpu_memory_p25 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP25" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (50th percentile) *)
let gpu_memory_p50 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP50" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (75th percentile) *)
let gpu_memory_p75 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP75" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (90th percentile) *)
let gpu_memory_p90 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP90" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (95th percentile) *)
let gpu_memory_p95 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP95" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (99th percentile) *)
let gpu_memory_p99 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP99" "float64" Field.(non_null named) Jsont.number

(** GPU memory usage (99.9th percentile) *)
let gpu_memory_p999 : (float, t) Selection.t =
  Field.scalar "gpuMemoryP999" "float64" Field.(non_null named) Jsont.number

(** Memory usage (25th percentile) *)
let memory_p25 : (float, t) Selection.t =
  Field.scalar "memoryP25" "float64" Field.(non_null named) Jsont.number

(** Memory usage (50th percentile) *)
let memory_p50 : (float, t) Selection.t =
  Field.scalar "memoryP50" "float64" Field.(non_null named) Jsont.number

(** Memory usage (75th percentile) *)
let memory_p75 : (float, t) Selection.t =
  Field.scalar "memoryP75" "float64" Field.(non_null named) Jsont.number

(** Memory usage (90th percentile) *)
let memory_p90 : (float, t) Selection.t =
  Field.scalar "memoryP90" "float64" Field.(non_null named) Jsont.number

(** Memory usage (95th percentile) *)
let memory_p95 : (float, t) Selection.t =
  Field.scalar "memoryP95" "float64" Field.(non_null named) Jsont.number

(** Memory usage (99th percentile) *)
let memory_p99 : (float, t) Selection.t =
  Field.scalar "memoryP99" "float64" Field.(non_null named) Jsont.number

(** Memory usage (99.9th percentile) *)
let memory_p999 : (float, t) Selection.t =
  Field.scalar "memoryP999" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (25th percentile) *)
let rx_bandwidth_bps_p25 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP25" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (50th percentile) *)
let rx_bandwidth_bps_p50 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP50" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (75th percentile) *)
let rx_bandwidth_bps_p75 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP75" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (90th percentile) *)
let rx_bandwidth_bps_p90 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP90" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (95th percentile) *)
let rx_bandwidth_bps_p95 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP95" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (99th percentile) *)
let rx_bandwidth_bps_p99 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP99" "float64" Field.(non_null named) Jsont.number

(** RX bandwidth (99.9th percentile) *)
let rx_bandwidth_bps_p999 : (float, t) Selection.t =
  Field.scalar "rxBandwidthBpsP999" "float64"
    Field.(non_null named)
    Jsont.number

include (
  struct
    let rx_bandwidth_p25 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP25" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p25 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP25"]
      (** RX bandwidth (25th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p50 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP50" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p50 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP50"]
      (** RX bandwidth (50th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p75 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP75" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p75 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP75"]
      (** RX bandwidth (75th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p90 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP90" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p90 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP90"]
      (** RX bandwidth (90th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p95 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP95" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p95 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP95"]
      (** RX bandwidth (95th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p99 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP99" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p99 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP99"]
      (** RX bandwidth (99th percentile) *)
    end)

include (
  struct
    let rx_bandwidth_p999 : (float, t) Selection.t =
      Field.scalar "rxBandwidthP999" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val rx_bandwidth_p999 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by rxBandwidthBpsP999"]
      (** RX bandwidth (99.9th percentile) *)
    end)

(** TX bandwidth (25th percentile) *)
let tx_bandwidth_bps_p25 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP25" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (50th percentile) *)
let tx_bandwidth_bps_p50 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP50" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (75th percentile) *)
let tx_bandwidth_bps_p75 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP75" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (90th percentile) *)
let tx_bandwidth_bps_p90 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP90" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (95th percentile) *)
let tx_bandwidth_bps_p95 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP95" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (99th percentile) *)
let tx_bandwidth_bps_p99 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP99" "float64" Field.(non_null named) Jsont.number

(** TX bandwidth (99.9th percentile) *)
let tx_bandwidth_bps_p999 : (float, t) Selection.t =
  Field.scalar "txBandwidthBpsP999" "float64"
    Field.(non_null named)
    Jsont.number

include (
  struct
    let tx_bandwidth_p25 : (float, t) Selection.t =
      Field.scalar "txBandwidthP25" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p25 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP25"]
      (** TX bandwidth (25th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p50 : (float, t) Selection.t =
      Field.scalar "txBandwidthP50" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p50 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP50"]
      (** TX bandwidth (50th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p75 : (float, t) Selection.t =
      Field.scalar "txBandwidthP75" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p75 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP75"]
      (** TX bandwidth (75th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p90 : (float, t) Selection.t =
      Field.scalar "txBandwidthP90" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p90 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP90"]
      (** TX bandwidth (90th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p95 : (float, t) Selection.t =
      Field.scalar "txBandwidthP95" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p95 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP95"]
      (** TX bandwidth (95th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p99 : (float, t) Selection.t =
      Field.scalar "txBandwidthP99" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p99 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP99"]
      (** TX bandwidth (99th percentile) *)
    end)

include (
  struct
    let tx_bandwidth_p999 : (float, t) Selection.t =
      Field.scalar "txBandwidthP999" "float64"
        Field.(non_null named)
        Jsont.number
  end :
    sig
      val tx_bandwidth_p999 : (float, t) Selection.t
      [@@ocaml.deprecated "Replaced by txBandwidthBpsP999"]
      (** TX bandwidth (99.9th percentile) *)
    end)
