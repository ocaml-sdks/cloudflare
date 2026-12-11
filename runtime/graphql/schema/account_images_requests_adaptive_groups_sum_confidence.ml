(** The object type [AccountImagesRequestsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.account_images_requests_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let requests (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "requests" "Confidence" Field.(non_null named) sel
