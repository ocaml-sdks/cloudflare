(** The enum [AccountVectorizeV2QueriesAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups_order_by

let avg_request_duration_ms :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_requestDurationMs"

let count : [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_hour :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetime"

let index_name :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "indexName"

let operation : [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "operation"

let quantiles_request_duration_ms_p25 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP25"

let quantiles_request_duration_ms_p50 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP50"

let quantiles_request_duration_ms_p75 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP75"

let quantiles_request_duration_ms_p90 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP90"

let quantiles_request_duration_ms_p95 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP95"

let quantiles_request_duration_ms_p999 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP999"

let quantiles_request_duration_ms_p99 :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_requestDurationMsP99"

let request_status :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestStatus"

let sum_queried_vector_dimensions :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_queriedVectorDimensions"

let sum_request_duration_ms :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_requestDurationMs"

let sum_served_vector_count :
    [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_servedVectorCount"
