(** The object type [AccountImagesRequestsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.account_images_requests_adaptive_groups_sum

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
