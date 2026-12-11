(** The input object [AccountContainersMetricsAdaptiveGroupsFilter_InputObject].
*)

open Graphql_select

type t = Types.account_containers_metrics_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let active :
    ( int,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "active" Jsont.int

let application_id :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "applicationId" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let deployment_id :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "deploymentId" Jsont.string

let durable_object_id :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "durableObjectId" Jsont.string

let instance_id :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "instanceId" Jsont.string

let labels :
    ( string,
      Filter.array,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "labels" Jsont.string

let location :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "location" Jsont.string

let placement_id :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "placementId" Jsont.string

let proc_type :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "procType" Jsont.string

let region :
    ( string,
      Filter.text,
      [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "region" Jsont.string
