(** The object type [ZoneEmailRoutingAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_email_routing_adaptive_groups_dimensions

(** Action routing rule apply into source email *)
let action : (string, t) Selection.t =
  Field.scalar "action" "string" Field.(non_null named) Jsont.string

(** ARC check status of the source email *)
let arc : (string, t) Selection.t =
  Field.scalar "arc" "string" Field.(non_null named) Jsont.string

(** The date the source email was received *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the source email was received *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the source email was received truncated to fifteen minutes
*)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the source email was received truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the source email was received truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the source email was received truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** DKIM check status of the source email *)
let dkim : (string, t) Selection.t =
  Field.scalar "dkim" "string" Field.(non_null named) Jsont.string

(** DMARC check status of the source email *)
let dmarc : (string, t) Selection.t =
  Field.scalar "dmarc" "string" Field.(non_null named) Jsont.string

(** Origin of email (incoming|forward|reply|newEmail|newEmailSending) *)
let event_type : (string, t) Selection.t =
  Field.scalar "eventType" "string" Field.(non_null named) Jsont.string

(** Is this the last event for this email? *)
let is_last_event : (int, t) Selection.t =
  Field.scalar "isLastEvent" "uint8" Field.(non_null named) Jsont.int

include (
  struct
    let is_ndr : (int, t) Selection.t =
      Field.scalar "isNDR" "uint8" Field.(non_null named) Jsont.int
  end :
    sig
      val is_ndr : (int, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use isNdr instead."]
      (** Is this event related to a NDR (bounce) email? *)
    end)

(** Is this event related to a NDR (bounce) email? *)
let is_ndr_2 : (int, t) Selection.t =
  Field.scalar "isNdr" "uint8" Field.(non_null named) Jsont.int

(** Source email is spam *)
let is_spam : (int, t) Selection.t =
  Field.scalar "isSpam" "uint8" Field.(non_null named) Jsont.int

(** The UUID of the routing rule matched by the source email (empty if no rule
    matched) *)
let rule_matched : (string, t) Selection.t =
  Field.scalar "ruleMatched" "string" Field.(non_null named) Jsont.string

(** ABR sample interval *)
let sample_interval : (int64, t) Selection.t =
  Field.scalar "sampleInterval" "uint32" Field.(non_null named) Scalar.int

(** Spam score value *)
let spam_score : (int64, t) Selection.t =
  Field.scalar "spamScore" "uint32" Field.(non_null named) Scalar.int

(** Spam threshold value *)
let spam_threshold : (int64, t) Selection.t =
  Field.scalar "spamThreshold" "uint32" Field.(non_null named) Scalar.int

(** SPF check status of the source email *)
let spf : (string, t) Selection.t =
  Field.scalar "spf" "string" Field.(non_null named) Jsont.string

(** The resulting outcome (action) for the email *)
let status : (string, t) Selection.t =
  Field.scalar "status" "string" Field.(non_null named) Jsont.string
