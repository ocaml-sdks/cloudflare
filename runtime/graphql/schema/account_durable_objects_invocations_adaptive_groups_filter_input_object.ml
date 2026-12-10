(** The input object
    [AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t =
  Types.account_durable_objects_invocations_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let colo_code :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let environment_name :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "environmentName" Jsont.string

let is_preview :
    ( int,
      Filter.ordered,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isPreview" Jsont.int

let name :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "name" Jsont.string

let namespace_id :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "namespaceId" Jsont.string

let object_id :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "objectId" Jsont.string

let preview_slug :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "previewSlug" Jsont.string

let script_name :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptName" Jsont.string

let script_version :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "scriptVersion" Jsont.string

let status :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Jsont.string

let type_ :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "type" Jsont.string
