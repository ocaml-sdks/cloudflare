(** The object type
    [ZoneFirewallEventsAdaptiveFirewallForAiCustomTopicCategoriesElem]. *)

open Graphql_select

type t =
  Types
  .zone_firewall_events_adaptive_firewall_for_ai_custom_topic_categories_elem

(** Topic score *)
let score : (int, t) Selection.t =
  Field.scalar "score" "uint8" Field.(non_null named) Jsont.int

(** Topic label *)
let topic_label : (string, t) Selection.t =
  Field.scalar "topicLabel" "string" Field.(non_null named) Jsont.string
