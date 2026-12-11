(** The input object
    [ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_workers_zone_invocations_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let constant_script_id :
    ( int64,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "constantScriptId" Scalar.int

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let http_response_status :
    ( int,
      Filter.ordered,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "httpResponseStatus" Jsont.int

let status :
    ( string,
      Filter.text,
      [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Jsont.string
