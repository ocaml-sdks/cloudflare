(** The enum [AccountVectorizeV2StorageAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_vectorize_v2_storage_adaptive_groups_order_by

let date : [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_hour :
    [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetime"

let index_name :
    [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "indexName"

let max_stored_vector_dimensions :
    [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_storedVectorDimensions"

let max_vector_count :
    [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_vectorCount"
