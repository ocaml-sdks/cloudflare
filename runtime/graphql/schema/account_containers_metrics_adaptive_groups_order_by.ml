(** The enum [AccountContainersMetricsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_order_by

let active : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "active"

let application_id :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "applicationId"

let avg_container_uptime :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_containerUptime"

let avg_cpu_load :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_cpuLoad"

let avg_cpu_utilization :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_cpuUtilization"

let avg_gpu_memory :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_gpuMemory"

let avg_memory : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "avg_memory"

let avg_rx_bandwidth_bps :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_rxBandwidthBps"

let avg_rx_bandwidth :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_rxBandwidth"

let avg_tx_bandwidth_bps :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_txBandwidthBps"

let avg_tx_bandwidth :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_txBandwidth"

let count : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let deployment_id :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "deploymentId"

let durable_object_id :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "durableObjectId"

let instance_id :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "instanceId"

let location : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "location"

let max_container_uptime :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_containerUptime"

let max_cpu_load :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_cpuLoad"

let max_cpu_utilization :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_cpuUtilization"

let max_disk_available :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_diskAvailable"

let max_disk_usage_percentage :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_diskUsagePercentage"

let max_disk_usage :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_diskUsage"

let max_gpu_memory :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_gpuMemory"

let max_memory : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "max_memory"

let max_rx_bandwidth_bps :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_rxBandwidthBps"

let max_rx_bandwidth :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_rxBandwidth"

let max_rx_bytes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_rxBytes"

let max_tx_bandwidth_bps :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_txBandwidthBps"

let max_tx_bandwidth :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_txBandwidth"

let max_tx_bytes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_txBytes"

let placement_id :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "placementId"

let proc_type : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "procType"

let quantiles_container_uptime_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP25"

let quantiles_container_uptime_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP50"

let quantiles_container_uptime_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP75"

let quantiles_container_uptime_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP90"

let quantiles_container_uptime_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP95"

let quantiles_container_uptime_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP999"

let quantiles_container_uptime_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_containerUptimeP99"

let quantiles_cpu_load_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP25"

let quantiles_cpu_load_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP50"

let quantiles_cpu_load_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP75"

let quantiles_cpu_load_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP90"

let quantiles_cpu_load_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP95"

let quantiles_cpu_load_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP999"

let quantiles_cpu_load_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuLoadP99"

let quantiles_cpu_utilization_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP25"

let quantiles_cpu_utilization_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP50"

let quantiles_cpu_utilization_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP75"

let quantiles_cpu_utilization_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP90"

let quantiles_cpu_utilization_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP95"

let quantiles_cpu_utilization_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP999"

let quantiles_cpu_utilization_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_cpuUtilizationP99"

let quantiles_disk_usage_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP25"

let quantiles_disk_usage_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP50"

let quantiles_disk_usage_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP75"

let quantiles_disk_usage_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP90"

let quantiles_disk_usage_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP95"

let quantiles_disk_usage_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP999"

let quantiles_disk_usage_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsageP99"

let quantiles_disk_usage_percentage_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP25"

let quantiles_disk_usage_percentage_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP50"

let quantiles_disk_usage_percentage_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP75"

let quantiles_disk_usage_percentage_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP90"

let quantiles_disk_usage_percentage_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP95"

let quantiles_disk_usage_percentage_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP999"

let quantiles_disk_usage_percentage_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_diskUsagePercentageP99"

let quantiles_gpu_memory_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP25"

let quantiles_gpu_memory_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP50"

let quantiles_gpu_memory_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP75"

let quantiles_gpu_memory_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP90"

let quantiles_gpu_memory_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP95"

let quantiles_gpu_memory_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP999"

let quantiles_gpu_memory_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_gpuMemoryP99"

let quantiles_memory_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP25"

let quantiles_memory_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP50"

let quantiles_memory_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP75"

let quantiles_memory_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP90"

let quantiles_memory_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP95"

let quantiles_memory_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP999"

let quantiles_memory_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_memoryP99"

let quantiles_rx_bandwidth_bps_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP25"

let quantiles_rx_bandwidth_bps_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP50"

let quantiles_rx_bandwidth_bps_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP75"

let quantiles_rx_bandwidth_bps_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP90"

let quantiles_rx_bandwidth_bps_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP95"

let quantiles_rx_bandwidth_bps_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP999"

let quantiles_rx_bandwidth_bps_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthBpsP99"

let quantiles_rx_bandwidth_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP25"

let quantiles_rx_bandwidth_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP50"

let quantiles_rx_bandwidth_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP75"

let quantiles_rx_bandwidth_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP90"

let quantiles_rx_bandwidth_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP95"

let quantiles_rx_bandwidth_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP999"

let quantiles_rx_bandwidth_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_rxBandwidthP99"

let quantiles_tx_bandwidth_bps_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP25"

let quantiles_tx_bandwidth_bps_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP50"

let quantiles_tx_bandwidth_bps_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP75"

let quantiles_tx_bandwidth_bps_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP90"

let quantiles_tx_bandwidth_bps_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP95"

let quantiles_tx_bandwidth_bps_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP999"

let quantiles_tx_bandwidth_bps_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthBpsP99"

let quantiles_tx_bandwidth_p25 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP25"

let quantiles_tx_bandwidth_p50 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP50"

let quantiles_tx_bandwidth_p75 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP75"

let quantiles_tx_bandwidth_p90 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP90"

let quantiles_tx_bandwidth_p95 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP95"

let quantiles_tx_bandwidth_p999 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP999"

let quantiles_tx_bandwidth_p99 :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_txBandwidthP99"

let region : [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "region"

let sum_allocated_cpu :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_allocatedCpu"

let sum_allocated_disk :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_allocatedDisk"

let sum_allocated_memory :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_allocatedMemory"

let sum_container_uptime :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_containerUptime"

let sum_cpu_time_sec :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_cpuTimeSec"

let sum_rx_bytes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rxBytes"

let sum_tx_bytes :
    [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_txBytes"
