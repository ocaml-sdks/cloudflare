(** The object type [AccountEmailSendingAdaptiveGroupsConfidence]. *)

open Graphql_select

type t = Types.account_email_sending_adaptive_groups_confidence

(** Number of emails processed, with confidence intervals *)
let count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "count" "Confidence" Field.(non_null named) sel

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number
