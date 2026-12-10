(** The object type [ZoneHttpRequests1dGroupsResponseStatusMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_response_status_map_elem

(** HTTP response status code returned to client *)
let edge_response_status : (int64, t) Selection.t =
  Field.scalar "edgeResponseStatus" "uint64" Field.(non_null named) Scalar.int

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
