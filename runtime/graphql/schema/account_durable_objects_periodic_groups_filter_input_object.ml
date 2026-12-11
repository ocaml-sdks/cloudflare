(** The input object [AccountDurableObjectsPeriodicGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_durable_objects_periodic_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let actor_memory_mb :
    ( int64,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "actorMemoryMb" Scalar.int

let colo_code :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let name :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "name" Jsont.string

let namespace_id :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "namespaceId" Jsont.string

let object_id :
    ( string,
      Filter.text,
      [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "objectId" Jsont.string
