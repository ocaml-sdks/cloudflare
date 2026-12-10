(** The input object [AccountR2OperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_r2_operations_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let action_status :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "actionStatus" Jsont.string

let action_type :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "actionType" Jsont.string

let bucket_name :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "bucketName" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let eyeball_region :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "eyeballRegion" Jsont.string

let object_name :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "objectName" Jsont.string

let response_status_code :
    ( int,
      Filter.ordered,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "responseStatusCode" Jsont.int

let storage_class :
    ( string,
      Filter.text,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "storageClass" Jsont.string

let tags :
    ( string,
      Filter.array,
      [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "tags" Jsont.string
