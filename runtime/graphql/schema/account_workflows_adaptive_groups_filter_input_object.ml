(** The input object [AccountWorkflowsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_workflows_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] Filter.condition list ->
    t =
  Filter.make

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let event_type :
    ( string,
      Filter.text,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "eventType" Jsont.string

let instance_id :
    ( string,
      Filter.text,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "instanceId" Jsont.string

let workflow_name :
    ( string,
      Filter.text,
      [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "workflowName" Jsont.string
