(** The enum [AccountWorkersInvocationsAdaptiveOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_order_by

let actor_namespace_id :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "actorNamespaceId"

let avg_sample_interval :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let cache_status : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "cacheStatus"

let colo_code : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "coloCode"

let constant_script_id :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "constantScriptId"

let date : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "datetime"

let dispatch_namespace_name :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "dispatchNamespaceName"

let environment_name :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "environmentName"

let event_type : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "eventType"

let http_response_status :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "httpResponseStatus"

let is_dispatcher : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "isDispatcher"

let is_preview : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "isPreview"

let max_cpu_time : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_cpuTime"

let max_duration : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_duration"

let max_gc_time_us : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "max_gcTimeUs"

let max_memory_usage_bytes :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_memoryUsageBytes"

let max_request_duration :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_requestDuration"

let max_response_body_size :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_responseBodySize"

let max_startup_cpu_time_us :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_startupCpuTimeUs"

let max_wall_time : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_wallTime"

let max_wasm_memory_bytes :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "max_wasmMemoryBytes"

let min_cpu_time : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "min_cpuTime"

let min_duration : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "min_duration"

let min_request_duration :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "min_requestDuration"

let min_response_body_size :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "min_responseBodySize"

let min_wall_time : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "min_wallTime"

let preview_constant_script_id :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "previewConstantScriptId"

let preview_slug : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "previewSlug"

let quantiles_cpu_time_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP25"

let quantiles_cpu_time_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP50"

let quantiles_cpu_time_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP75"

let quantiles_cpu_time_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP90"

let quantiles_cpu_time_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP95"

let quantiles_cpu_time_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP999"

let quantiles_cpu_time_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_cpuTimeP99"

let quantiles_duration_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP25"

let quantiles_duration_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP50"

let quantiles_duration_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP75"

let quantiles_duration_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP90"

let quantiles_duration_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP95"

let quantiles_duration_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP999"

let quantiles_duration_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_durationP99"

let quantiles_gc_time_us_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP25"

let quantiles_gc_time_us_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP50"

let quantiles_gc_time_us_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP75"

let quantiles_gc_time_us_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP90"

let quantiles_gc_time_us_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP95"

let quantiles_gc_time_us_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP999"

let quantiles_gc_time_us_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_gcTimeUsP99"

let quantiles_memory_usage_bytes_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP25"

let quantiles_memory_usage_bytes_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP50"

let quantiles_memory_usage_bytes_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP75"

let quantiles_memory_usage_bytes_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP90"

let quantiles_memory_usage_bytes_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP95"

let quantiles_memory_usage_bytes_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP999"

let quantiles_memory_usage_bytes_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_memoryUsageBytesP99"

let quantiles_request_duration_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP25"

let quantiles_request_duration_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP50"

let quantiles_request_duration_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP75"

let quantiles_request_duration_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP90"

let quantiles_request_duration_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP95"

let quantiles_request_duration_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP999"

let quantiles_request_duration_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_requestDurationP99"

let quantiles_response_body_size_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP25"

let quantiles_response_body_size_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP50"

let quantiles_response_body_size_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP75"

let quantiles_response_body_size_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP90"

let quantiles_response_body_size_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP95"

let quantiles_response_body_size_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP999"

let quantiles_response_body_size_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_responseBodySizeP99"

let quantiles_startup_cpu_time_us_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP25"

let quantiles_startup_cpu_time_us_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP50"

let quantiles_startup_cpu_time_us_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP75"

let quantiles_startup_cpu_time_us_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP90"

let quantiles_startup_cpu_time_us_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP95"

let quantiles_startup_cpu_time_us_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP999"

let quantiles_startup_cpu_time_us_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_startupCpuTimeUsP99"

let quantiles_wall_time_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP25"

let quantiles_wall_time_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP50"

let quantiles_wall_time_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP75"

let quantiles_wall_time_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP90"

let quantiles_wall_time_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP95"

let quantiles_wall_time_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP999"

let quantiles_wall_time_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wallTimeP99"

let quantiles_wasm_memory_bytes_p25 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP25"

let quantiles_wasm_memory_bytes_p50 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP50"

let quantiles_wasm_memory_bytes_p75 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP75"

let quantiles_wasm_memory_bytes_p90 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP90"

let quantiles_wasm_memory_bytes_p95 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP95"

let quantiles_wasm_memory_bytes_p999 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP999"

let quantiles_wasm_memory_bytes_p99 :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "quantiles_wasmMemoryBytesP99"

let script_name : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "scriptName"

let script_tag : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "scriptTag"

let script_version : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "scriptVersion"

let stable_id : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "stableId"

let status : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "status"

let sum_client_disconnects :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_clientDisconnects"

let sum_cpu_time_us : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "sum_cpuTimeUs"

let sum_duration : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_duration"

let sum_errors : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_errors"

let sum_full_gc_count :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_fullGcCount"

let sum_gc_time_us : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "sum_gcTimeUs"

let sum_request_duration :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_requestDuration"

let sum_requests : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_requests"

let sum_response_body_size :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_responseBodySize"

let sum_startup_cpu_time_us :
    [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_startupCpuTimeUs"

let sum_subrequests : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column
    =
  Order.column "sum_subrequests"

let sum_wall_time : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "sum_wallTime"

let usage_model : [ `AccountWorkersInvocationsAdaptiveOrderBy ] Order.column =
  Order.column "usageModel"
