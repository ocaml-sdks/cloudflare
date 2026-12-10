(** The input object
    [AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t =
  Types.account_queue_message_operations_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let action_type :
    ( string,
      Filter.text,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "actionType" Jsont.string

let consumer_type :
    ( string,
      Filter.text,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "consumerType" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let datetime_six_hours :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeSixHours" Scalar.date_time

let outcome :
    ( string,
      Filter.text,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "outcome" Jsont.string

let queue_id :
    ( string,
      Filter.text,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "queueId" Jsont.string

let tags :
    ( string,
      Filter.array,
      [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "tags" Jsont.string
