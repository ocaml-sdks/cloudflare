(** The object type [ZoneHttpRequests1dGroupsThreatPathingMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_threat_pathing_map_elem

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

(** Threat type *)
let threat_pathing_name : (string, t) Selection.t =
  Field.scalar "threatPathingName" "string" Field.(non_null named) Jsont.string
