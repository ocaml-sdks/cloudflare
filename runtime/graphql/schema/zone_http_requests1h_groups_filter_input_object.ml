(** The input object [ZoneHttpRequests1hGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneHttpRequests1hGroupsFilter_InputObject ] Filter.condition list -> t =
  Filter.make

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneHttpRequests1hGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequests1hGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time
