(** The input object
    [AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ]
    Filter.condition
    list ->
    t =
  Filter.make

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let index_name :
    ( string,
      Filter.text,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "indexName" Jsont.string

let operation :
    ( string,
      Filter.text,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "operation" Jsont.string

let request_status :
    ( string,
      Filter.text,
      [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestStatus" Jsont.string
