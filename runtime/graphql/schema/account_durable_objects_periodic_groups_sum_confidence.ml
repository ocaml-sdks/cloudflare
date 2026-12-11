(** The object type [AccountDurableObjectsPeriodicGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let active_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "activeTime" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let cpu_time (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "cpuTime" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let duration (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "duration" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let exceeded_cpu_errors (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "exceededCpuErrors" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let exceeded_memory_errors (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "exceededMemoryErrors" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let fatal_internal_errors (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "fatalInternalErrors" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let inbound_websocket_msg_count (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "inboundWebsocketMsgCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let outbound_websocket_msg_count (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "outboundWebsocketMsgCount" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_read (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "rowsRead" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let rows_written (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "rowsWritten" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let storage_deletes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "storageDeletes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let storage_read_units (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "storageReadUnits" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let storage_write_units (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "storageWriteUnits" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let subrequests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t
    =
  Field.obj "subrequests" "Confidence" Field.(non_null named) sel
