(** The enum [AccountDurableObjectsSqlStorageGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_durable_objects_sql_storage_groups_order_by

let date : [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime_six_hours :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetimeSixHours"

let datetime : [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_stored_bytes :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "max_storedBytes"

let namespace_id :
    [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Order.column =
  Order.column "namespaceId"
