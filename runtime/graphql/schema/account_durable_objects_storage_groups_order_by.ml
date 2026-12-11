(** The enum [AccountDurableObjectsStorageGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_durable_objects_storage_groups_order_by

let date : [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column
    =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_stored_bytes :
    [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column =
  Order.column "max_storedBytes"

let namespace_ids : [ `AccountDurableObjectsStorageGroupsOrderBy ] Order.column
    =
  Order.column "namespaceIds"
