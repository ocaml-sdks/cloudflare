(** The input object [AccountEmailSendingAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.account_email_sending_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] Filter.condition
    list ->
    t =
  Filter.make

let arc :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "arc" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let dkim :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "dkim" Jsont.string

let dmarc :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "dmarc" Jsont.string

let envelope_to :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "envelopeTo" Jsont.string

let envelope_tos :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "envelopeTos" Jsont.string

let error_attribution :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "errorAttribution" Jsont.string

let error_cause :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "errorCause" Jsont.string

let event_type :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "eventType" Jsont.string

let is_last_event :
    ( int,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isLastEvent" Jsont.int

let is_ndr :
    ( int,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isNDR" Jsont.int

let is_ndr_2 :
    ( int,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isNdr" Jsont.int

let is_spam :
    ( int,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isSpam" Jsont.int

let is_verified_recipient :
    ( int,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isVerifiedRecipient" Jsont.int

let sample_interval :
    ( int64,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sampleInterval" Scalar.int

let sending_domain :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sendingDomain" Jsont.string

let spam_score :
    ( int64,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spamScore" Scalar.int

let spam_threshold :
    ( int64,
      Filter.ordered,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spamThreshold" Scalar.int

let spf :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "spf" Jsont.string

let status :
    ( string,
      Filter.text,
      [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "status" Jsont.string
