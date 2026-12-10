(** The object type [ZoneHttpRequests1dGroupsUniq]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_uniq

(** A number of unique IPs *)
let uniques : (int64, t) Selection.t =
  Field.scalar "uniques" "uint64" Field.(non_null named) Scalar.int
