(** The object type [AccountDurableObjectsPeriodicGroupsMax]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_max

(** Maximum active websocket connections in the time window *)
let active_websocket_connections : (int, t) Selection.t =
  Field.scalar "activeWebsocketConnections" "uint16"
    Field.(non_null named)
    Jsont.int

(** Maximum isolate memory usage reported by Durable Object periodic metrics -
    bytes *)
let memory_usage_bytes : (float, t) Selection.t =
  Field.scalar "memoryUsageBytes" "float64" Field.(non_null named) Jsont.number
