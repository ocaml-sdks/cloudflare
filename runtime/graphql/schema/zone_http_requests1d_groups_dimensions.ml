(** The object type [ZoneHttpRequests1dGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_dimensions

(** Request date *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date
