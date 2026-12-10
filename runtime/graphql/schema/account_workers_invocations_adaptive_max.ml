(** The object type [AccountWorkersInvocationsAdaptiveMax]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_max

(** Maximum CPU time for one request - microseconds *)
let cpu_time : (float, t) Selection.t =
  Field.scalar "cpuTime" "float64" Field.(non_null named) Jsont.number

(** Maximum duration of one request - GB*s *)
let duration : (float, t) Selection.t =
  Field.scalar "duration" "float64" Field.(non_null named) Jsont.number

(** Maximum garbage collection time for one Worker invocation - microseconds *)
let gc_time_us : (float, t) Selection.t =
  Field.scalar "gcTimeUs" "float64" Field.(non_null named) Jsont.number

(** Maximum V8 isolate memory usage across Worker invocations - bytes *)
let memory_usage_bytes : (float, t) Selection.t =
  Field.scalar "memoryUsageBytes" "float64" Field.(non_null named) Jsont.number

(** Maximum Request Duration in microseconds *)
let request_duration : (float, t) Selection.t =
  Field.scalar "requestDuration" "float64" Field.(non_null named) Jsont.number

(** Maximum response body size for one request - bytes *)
let response_body_size : (float, t) Selection.t =
  Field.scalar "responseBodySize" "float64" Field.(non_null named) Jsont.number

(** Maximum CPU time spent starting a Worker isolate, including script parsing,
    for one Worker invocation - microseconds *)
let startup_cpu_time_us : (float, t) Selection.t =
  Field.scalar "startupCpuTimeUs" "float64" Field.(non_null named) Jsont.number

(** Maximum wall time for one request - microseconds *)
let wall_time : (float, t) Selection.t =
  Field.scalar "wallTime" "float64" Field.(non_null named) Jsont.number

(** Maximum WebAssembly linear memory usage across Worker invocations - bytes *)
let wasm_memory_bytes : (float, t) Selection.t =
  Field.scalar "wasmMemoryBytes" "float64" Field.(non_null named) Jsont.number
