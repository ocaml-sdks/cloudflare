(** The object type [ZoneFirewallEventsAdaptiveMetadataElem]. *)

open Graphql_select

type t = Types.zone_firewall_events_adaptive_metadata_elem

(** The key of the metadata. Key format can vary by Cloudflare security product
    and can change over time. *)
let key : (string, t) Selection.t =
  Field.scalar "key" "string" Field.(non_null named) Jsont.string

(** The value of the metadata. Value format can vary by Cloudflare security
    product and can change over time. *)
let value : (string, t) Selection.t =
  Field.scalar "value" "string" Field.(non_null named) Jsont.string
