(** The object type [AccountWorkersInvocationsAdaptiveQuantiles]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_quantiles

(** CPU time 25th percentile - microseconds *)
let cpu_time_p25 : (float, t) Selection.t =
  Field.scalar "cpuTimeP25" "float32" Field.(non_null named) Jsont.number

(** CPU time 50th percentile - microseconds *)
let cpu_time_p50 : (float, t) Selection.t =
  Field.scalar "cpuTimeP50" "float32" Field.(non_null named) Jsont.number

(** CPU time 75th percentile - microseconds *)
let cpu_time_p75 : (float, t) Selection.t =
  Field.scalar "cpuTimeP75" "float32" Field.(non_null named) Jsont.number

(** CPU time 90th percentile - microseconds *)
let cpu_time_p90 : (float, t) Selection.t =
  Field.scalar "cpuTimeP90" "float32" Field.(non_null named) Jsont.number

(** CPU time 95th percentile - microseconds *)
let cpu_time_p95 : (float, t) Selection.t =
  Field.scalar "cpuTimeP95" "float32" Field.(non_null named) Jsont.number

(** CPU time 99th percentile - microseconds *)
let cpu_time_p99 : (float, t) Selection.t =
  Field.scalar "cpuTimeP99" "float32" Field.(non_null named) Jsont.number

(** CPU time 99.9th percentile - microseconds *)
let cpu_time_p999 : (float, t) Selection.t =
  Field.scalar "cpuTimeP999" "float32" Field.(non_null named) Jsont.number

(** Duration 25th percentile - GB*s *)
let duration_p25 : (float, t) Selection.t =
  Field.scalar "durationP25" "float32" Field.(non_null named) Jsont.number

(** Duration 50th percentile - GB*s *)
let duration_p50 : (float, t) Selection.t =
  Field.scalar "durationP50" "float32" Field.(non_null named) Jsont.number

(** Duration 75th percentile - GB*s *)
let duration_p75 : (float, t) Selection.t =
  Field.scalar "durationP75" "float32" Field.(non_null named) Jsont.number

(** Duration 90th percentile - GB*s *)
let duration_p90 : (float, t) Selection.t =
  Field.scalar "durationP90" "float32" Field.(non_null named) Jsont.number

(** Duration 95th percentile - GB*s *)
let duration_p95 : (float, t) Selection.t =
  Field.scalar "durationP95" "float32" Field.(non_null named) Jsont.number

(** Duration 99th percentile - GB*s *)
let duration_p99 : (float, t) Selection.t =
  Field.scalar "durationP99" "float32" Field.(non_null named) Jsont.number

(** Duration 99.9th percentile - GB*s *)
let duration_p999 : (float, t) Selection.t =
  Field.scalar "durationP999" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 25th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p25 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP25" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 50th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p50 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP50" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 75th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p75 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP75" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 90th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p90 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP90" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 95th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p95 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP95" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 99th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p99 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP99" "float32" Field.(non_null named) Jsont.number

(** Garbage collection time 99.9th percentile across Worker invocations -
    microseconds *)
let gc_time_us_p999 : (float, t) Selection.t =
  Field.scalar "gcTimeUsP999" "float32" Field.(non_null named) Jsont.number

(** V8 isolate memory usage 25th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p25 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP25" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 50th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p50 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP50" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 75th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p75 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP75" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 90th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p90 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP90" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 95th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p95 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP95" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 99th percentile across Worker invocations - bytes *)
let memory_usage_bytes_p99 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP99" "float32"
    Field.(non_null named)
    Jsont.number

(** V8 isolate memory usage 99.9th percentile across Worker invocations - bytes
*)
let memory_usage_bytes_p999 : (float, t) Selection.t =
  Field.scalar "memoryUsageBytesP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 25th percentile - microseconds *)
let request_duration_p25 : (float, t) Selection.t =
  Field.scalar "requestDurationP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 50th percentile - microseconds *)
let request_duration_p50 : (float, t) Selection.t =
  Field.scalar "requestDurationP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 75th percentile - microseconds *)
let request_duration_p75 : (float, t) Selection.t =
  Field.scalar "requestDurationP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 90th percentile - microseconds *)
let request_duration_p90 : (float, t) Selection.t =
  Field.scalar "requestDurationP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 95th percentile - microseconds *)
let request_duration_p95 : (float, t) Selection.t =
  Field.scalar "requestDurationP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 99th percentile - microseconds *)
let request_duration_p99 : (float, t) Selection.t =
  Field.scalar "requestDurationP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Request duration 99.9th percentile - microseconds *)
let request_duration_p999 : (float, t) Selection.t =
  Field.scalar "requestDurationP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 25th percentile - bytes *)
let response_body_size_p25 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 50th percentile - bytes *)
let response_body_size_p50 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 75th percentile - bytes *)
let response_body_size_p75 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 90th percentile - bytes *)
let response_body_size_p90 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 95th percentile - bytes *)
let response_body_size_p95 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 99th percentile - bytes *)
let response_body_size_p99 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Response body size 99.9th percentile - bytes *)
let response_body_size_p999 : (float, t) Selection.t =
  Field.scalar "responseBodySizeP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 25th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p25 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 50th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p50 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 75th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p75 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 90th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p90 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 95th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p95 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 99th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p99 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Isolate startup CPU time 99.9th percentile across Worker invocations, 0 for
    invocations that did not report an isolate startup - microseconds *)
let startup_cpu_time_us_p999 : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUsP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Wall time 25th percentile - microseconds *)
let wall_time_p25 : (float, t) Selection.t =
  Field.scalar "wallTimeP25" "float32" Field.(non_null named) Jsont.number

(** Wall time 50th percentile - microseconds *)
let wall_time_p50 : (float, t) Selection.t =
  Field.scalar "wallTimeP50" "float32" Field.(non_null named) Jsont.number

(** Wall time 75th percentile - microseconds *)
let wall_time_p75 : (float, t) Selection.t =
  Field.scalar "wallTimeP75" "float32" Field.(non_null named) Jsont.number

(** Wall time 90th percentile - microseconds *)
let wall_time_p90 : (float, t) Selection.t =
  Field.scalar "wallTimeP90" "float32" Field.(non_null named) Jsont.number

(** Wall time 95th percentile - microseconds *)
let wall_time_p95 : (float, t) Selection.t =
  Field.scalar "wallTimeP95" "float32" Field.(non_null named) Jsont.number

(** Wall time 99th percentile - microseconds *)
let wall_time_p99 : (float, t) Selection.t =
  Field.scalar "wallTimeP99" "float32" Field.(non_null named) Jsont.number

(** Wall time 99.9th percentile - microseconds *)
let wall_time_p999 : (float, t) Selection.t =
  Field.scalar "wallTimeP999" "float32" Field.(non_null named) Jsont.number

(** WebAssembly linear memory usage 25th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p25 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP25" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 50th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p50 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP50" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 75th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p75 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP75" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 90th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p90 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP90" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 95th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p95 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP95" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 99th percentile across Worker invocations -
    bytes *)
let wasm_memory_bytes_p99 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP99" "float32"
    Field.(non_null named)
    Jsont.number

(** WebAssembly linear memory usage 99.9th percentile across Worker invocations
    \- bytes *)
let wasm_memory_bytes_p999 : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytesP999" "float32"
    Field.(non_null named)
    Jsont.number
