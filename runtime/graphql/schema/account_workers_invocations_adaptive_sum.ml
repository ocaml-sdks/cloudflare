(** The object type [AccountWorkersInvocationsAdaptiveSum]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_sum

(** Sum of client disconnects *)
let client_disconnects : (int64, t) Selection.t =
  Field.scalar "clientDisconnects" "uint64" Field.(non_null named) Scalar.int

(** Sum of cpu time in us *)
let cpu_time_us : (int64, t) Selection.t =
  Field.scalar "cpuTimeUs" "uint64" Field.(non_null named) Scalar.int

(** Sum of Duration - GB*s *)
let duration : (float, t) Selection.t =
  Field.scalar "duration" "float64" Field.(non_null named) Jsont.number

(** Sum of Errors *)
let errors : (int64, t) Selection.t =
  Field.scalar "errors" "uint64" Field.(non_null named) Scalar.int

(** Sum of full (mark-compact) garbage collections that finished during Worker
    invocations *)
let full_gc_count : (int64, t) Selection.t =
  Field.scalar "fullGcCount" "uint64" Field.(non_null named) Scalar.int

(** Sum of time V8 spent in garbage collection during Worker invocations,
    already included in cpuTimeUs - microseconds *)
let gc_time_us : (int64, t) Selection.t =
  Field.scalar "gcTimeUs" "uint64" Field.(non_null named) Scalar.int

(** Sum of Request Duration in microseconds *)
let request_duration : (float, t) Selection.t =
  Field.scalar "requestDuration" "float64" Field.(non_null named) Jsont.number

(** Sum of Requests *)
let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

(** Sum of Response Body Sizes *)
let response_body_size : (int64, t) Selection.t =
  Field.scalar "responseBodySize" "uint64" Field.(non_null named) Scalar.int

(** Sum of CPU time spent starting Worker isolates, including script parsing.
    Not included in cpuTimeUs. Each startup is counted once, on the first
    invocation to complete on the new isolate - microseconds *)
let startup_cpu_time_us : (int64, t) Selection.t =
  Field.scalar "startupCpuTimeUs" "uint64" Field.(non_null named) Scalar.int

(** Sum of Subrequests *)
let subrequests : (int64, t) Selection.t =
  Field.scalar "subrequests" "uint64" Field.(non_null named) Scalar.int

(** Sum of Wall Time *)
let wall_time : (int64, t) Selection.t =
  Field.scalar "wallTime" "uint64" Field.(non_null named) Scalar.int
