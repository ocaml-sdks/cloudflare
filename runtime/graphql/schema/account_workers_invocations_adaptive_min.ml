(** The object type [AccountWorkersInvocationsAdaptiveMin]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_min

(** Minimum CPU time for one request - microseconds *)
let cpu_time : (float, t) Selection.t =
  Field.scalar "cpuTime" "float64" Field.(non_null named) Jsont.number

(** Minimum duration of one request - GB*s *)
let duration : (float, t) Selection.t =
  Field.scalar "duration" "float64" Field.(non_null named) Jsont.number

(** Minimum Request Duration in microseconds *)
let request_duration : (float, t) Selection.t =
  Field.scalar "requestDuration" "float64" Field.(non_null named) Jsont.number

(** Minimum response body size for one request - bytes *)
let response_body_size : (float, t) Selection.t =
  Field.scalar "responseBodySize" "float64" Field.(non_null named) Jsont.number

(** Minimum wall time for one request - microseconds *)
let wall_time : (float, t) Selection.t =
  Field.scalar "wallTime" "float64" Field.(non_null named) Jsont.number
