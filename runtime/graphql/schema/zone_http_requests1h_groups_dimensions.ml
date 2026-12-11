(** The object type [ZoneHttpRequests1hGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_dimensions

(** Request date *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request datetime truncated to the hour *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time
