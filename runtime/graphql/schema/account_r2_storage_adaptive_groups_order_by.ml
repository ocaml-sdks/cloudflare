(** The enum [AccountR2StorageAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_r2_storage_adaptive_groups_order_by

let bucket_name : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "bucketName"

let date : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let max_metadata_size : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "max_metadataSize"

let max_object_count : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_objectCount"

let max_payload_size : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_payloadSize"

let max_upload_count : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "max_uploadCount"

let storage_class : [ `AccountR2StorageAdaptiveGroupsOrderBy ] Order.column =
  Order.column "storageClass"
