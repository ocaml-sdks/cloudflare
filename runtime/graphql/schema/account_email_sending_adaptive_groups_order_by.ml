(** The enum [AccountEmailSendingAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.account_email_sending_adaptive_groups_order_by

let arc : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "arc"

let count : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "datetimeMinute"

let datetime : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let dkim : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "dkim"

let dmarc : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "dmarc"

let envelope_to : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "envelopeTo"

let envelope_tos : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "envelopeTos"

let error_attribution :
    [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "errorAttribution"

let error_cause : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "errorCause"

let event_type : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "eventType"

let is_email_sending :
    [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isEmailSending"

let is_last_event : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isLastEvent"

let is_ndr : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isNDR"

let is_ndr_2 : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isNdr"

let is_spam : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isSpam"

let is_verified_recipient :
    [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isVerifiedRecipient"

let sample_interval : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sampleInterval"

let sending_domain : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "sendingDomain"

let spam_score : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "spamScore"

let spam_threshold : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "spamThreshold"

let spf : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "spf"

let status : [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Order.column =
  Order.column "status"
