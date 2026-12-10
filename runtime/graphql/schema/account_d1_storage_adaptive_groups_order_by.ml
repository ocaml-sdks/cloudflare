(** The enum [AccountD1StorageAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_d1_storage_adaptive_groups_order_by

let database_id : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "databaseId"

let date : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeSixHours"

let datetime : [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_database_size_bytes :
    [ `AccountD1StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_databaseSizeBytes"
