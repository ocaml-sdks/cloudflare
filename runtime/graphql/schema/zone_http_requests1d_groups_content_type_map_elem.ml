(** The object type [ZoneHttpRequests1dGroupsContentTypeMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_content_type_map_elem

(** Bytes returned to client *)
let bytes : (int64, t) Selection.t =
  Field.scalar "bytes" "uint64" Field.(non_null named) Scalar.int

(** Content type returned to client *)
let edge_response_content_type_name : (string, t) Selection.t =
  Field.scalar "edgeResponseContentTypeName" "string"
    Field.(non_null named)
    Jsont.string

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
