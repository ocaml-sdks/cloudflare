(** The object type [AccountWorkersSubrequestsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.account_workers_subrequests_adaptive_groups_quantiles

(** Response drained time 25th percentile - microseconds *)
let time_to_response_drained_us_p25 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 50th percentile - microseconds *)
let time_to_response_drained_us_p50 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 75th percentile - microseconds *)
let time_to_response_drained_us_p75 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 90th percentile - microseconds *)
let time_to_response_drained_us_p90 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 95th percentile - microseconds *)
let time_to_response_drained_us_p95 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 99th percentile - microseconds *)
let time_to_response_drained_us_p99 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Response drained time 999th percentile - microseconds *)
let time_to_response_drained_us_p999 : (float, t) Selection.t =
  Field.scalar "timeToResponseDrainedUsP999" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 25th percentile - microseconds *)
let time_to_response_us_p25 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP25" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 50th percentile - microseconds *)
let time_to_response_us_p50 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP50" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 75th percentile - microseconds *)
let time_to_response_us_p75 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP75" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 90th percentile - microseconds *)
let time_to_response_us_p90 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP90" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 95th percentile - microseconds *)
let time_to_response_us_p95 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP95" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 99th percentile - microseconds *)
let time_to_response_us_p99 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP99" "float32"
    Field.(non_null named)
    Jsont.number

(** Response time 999th percentile - microseconds *)
let time_to_response_us_p999 : (float, t) Selection.t =
  Field.scalar "timeToResponseUsP999" "float32"
    Field.(non_null named)
    Jsont.number
