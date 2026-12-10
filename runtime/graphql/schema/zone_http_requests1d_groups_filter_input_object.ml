(** The input object [ZoneHttpRequests1dGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneHttpRequests1dGroupsFilter_InputObject ] Filter.condition list -> t =
  Filter.make

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneHttpRequests1dGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date
