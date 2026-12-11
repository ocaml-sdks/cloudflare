(** The input object [ZoneEmailRoutingAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_email_routing_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] Filter.condition list ->
    t =
  Filter.make

let action :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "action" Jsont.string

let arc :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "arc" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let dkim :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "dkim" Jsont.string

let dmarc :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "dmarc" Jsont.string

let event_type :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "eventType" Jsont.string

let is_last_event :
    ( int,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isLastEvent" Jsont.int

let is_ndr :
    ( int,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isNDR" Jsont.int

let is_ndr_2 :
    ( int,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isNdr" Jsont.int

let is_spam :
    ( int,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isSpam" Jsont.int

let rule_matched :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "ruleMatched" Jsont.string

let sample_interval :
    ( int64,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sampleInterval" Scalar.int

let spam_score :
    ( int64,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spamScore" Scalar.int

let spam_threshold :
    ( int64,
      Filter.ordered,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spamThreshold" Scalar.int

let spf :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spf" Jsont.string

let status :
    ( string,
      Filter.text,
      [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Jsont.string
