(** The object type [AccountDurableObjectsPeriodicGroupsSum]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_sum

(** Sum of active time - microseconds *)
let active_time : (int64, t) Selection.t =
  Field.scalar "activeTime" "uint64" Field.(non_null named) Scalar.int

(** Sum of CPU time - microseconds *)
let cpu_time : (int64, t) Selection.t =
  Field.scalar "cpuTime" "uint64" Field.(non_null named) Scalar.int

(** Sum of Duration - GB*s, weighted by the configured Durable Object memory
    limit *)
let duration : (float, t) Selection.t =
  Field.scalar "duration" "float64" Field.(non_null named) Jsont.number

(** Sum of CPU exceeded errors *)
let exceeded_cpu_errors : (int64, t) Selection.t =
  Field.scalar "exceededCpuErrors" "uint64" Field.(non_null named) Scalar.int

(** Sum of memory exceeded errors *)
let exceeded_memory_errors : (int64, t) Selection.t =
  Field.scalar "exceededMemoryErrors" "uint64" Field.(non_null named) Scalar.int

(** Sum of fatal internal server errors *)
let fatal_internal_errors : (int64, t) Selection.t =
  Field.scalar "fatalInternalErrors" "uint64" Field.(non_null named) Scalar.int

(** Sum of incoming websocket messages *)
let inbound_websocket_msg_count : (int64, t) Selection.t =
  Field.scalar "inboundWebsocketMsgCount" "uint64"
    Field.(non_null named)
    Scalar.int

(** Sum of outbound websocket messages *)
let outbound_websocket_msg_count : (int64, t) Selection.t =
  Field.scalar "outboundWebsocketMsgCount" "uint64"
    Field.(non_null named)
    Scalar.int

(** Sum of rows read (by sqlite backed DOs) *)
let rows_read : (int64, t) Selection.t =
  Field.scalar "rowsRead" "uint64" Field.(non_null named) Scalar.int

(** Sum of rows written (by sqlite backed DOs) *)
let rows_written : (int64, t) Selection.t =
  Field.scalar "rowsWritten" "uint64" Field.(non_null named) Scalar.int

(** Sum of storage deletes (by non-sqlite backed DOs) *)
let storage_deletes : (int64, t) Selection.t =
  Field.scalar "storageDeletes" "uint64" Field.(non_null named) Scalar.int

(** Sum of storage reads - in 4KB units (by non-sqlite backed DOs) *)
let storage_read_units : (int64, t) Selection.t =
  Field.scalar "storageReadUnits" "uint64" Field.(non_null named) Scalar.int

(** Sum of storage writes - in 4KB units (by non-sqlite backed DOs) *)
let storage_write_units : (int64, t) Selection.t =
  Field.scalar "storageWriteUnits" "uint64" Field.(non_null named) Scalar.int

(** Sum of subrequests *)
let subrequests : (int64, t) Selection.t =
  Field.scalar "subrequests" "uint64" Field.(non_null named) Scalar.int
