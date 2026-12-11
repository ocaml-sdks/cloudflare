(** The object type [AccountImagesRequestsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.account_images_requests_adaptive_groups_avg

let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
