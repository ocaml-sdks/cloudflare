(** The object type [ZoneHttpRequests1hGroupsIpClassMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_ip_class_map_elem

(** IP class *)
let ip_type : (string, t) Selection.t =
  Field.scalar "ipType" "string" Field.(non_null named) Jsont.string

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
