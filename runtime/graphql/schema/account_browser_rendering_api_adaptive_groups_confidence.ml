(** The object type [AccountBrowserRenderingApiAdaptiveGroupsConfidence]. *)

open Graphql_select

type t = Types.account_browser_rendering_api_adaptive_groups_confidence

(** Total number of Browser Run REST API requests for an account, with
    confidence intervals *)
let count (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "count" "Confidence" Field.(non_null named) sel

(** Confidence level that was requested *)
let level : (float, t) Selection.t =
  Field.scalar "level" "float64" Field.(non_null named) Jsont.number
