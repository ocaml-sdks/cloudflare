(** The object type [ZoneFirewallEventsAdaptiveJa4SignalsElem]. *)

open Graphql_select

type t = Types.zone_firewall_events_adaptive_ja4_signals_elem

(** Signal name *)
let signal_name : (string, t) Selection.t =
  Field.scalar "signalName" "string" Field.(non_null named) Jsont.string

(** Signal value *)
let signal_value : (float, t) Selection.t =
  Field.scalar "signalValue" "float32" Field.(non_null named) Jsont.number
