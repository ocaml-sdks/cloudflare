(** The enum [AccountKvStorageAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_kv_storage_adaptive_groups_order_by

let date : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_byte_count : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_byteCount"

let max_key_count : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_keyCount"

let namespace_id : [ `AccountKvStorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "namespaceId"
