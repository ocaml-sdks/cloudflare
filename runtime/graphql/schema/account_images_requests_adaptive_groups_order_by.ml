(** The enum [AccountImagesRequestsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_images_requests_adaptive_groups_order_by

let avg_sample_interval :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let date : [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeHour"

let datetime_minute :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let edge_response_bytes :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseBytes"

let edge_response_status :
    [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseStatus"

let sum_requests : [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sum_requests"
