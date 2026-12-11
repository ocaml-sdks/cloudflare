(** The enum [ZoneEmailRoutingAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_email_routing_adaptive_groups_order_by

let action : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "action"

let arc : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "arc"

let count : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let dkim : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "dkim"

let dmarc : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "dmarc"

let event_type : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "eventType"

let is_email_sending : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isEmailSending"

let is_last_event : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isLastEvent"

let is_ndr : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isNDR"

let is_ndr_2 : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isNdr"

let is_spam : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isSpam"

let is_verified_recipient :
    [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isVerifiedRecipient"

let rule_matched : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ruleMatched"

let sample_interval : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sampleInterval"

let spam_score : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "spamScore"

let spam_threshold : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "spamThreshold"

let spf : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "spf"

let status : [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "status"
