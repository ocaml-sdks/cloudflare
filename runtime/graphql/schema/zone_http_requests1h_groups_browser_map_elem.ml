(** The object type [ZoneHttpRequests1hGroupsBrowserMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_browser_map_elem

(** Successful requests for HTML content *)
let page_views : (int64, t) Selection.t =
  Field.scalar "pageViews" "uint64" Field.(non_null named) Scalar.int

(** Browser type *)
let ua_browser_family : (string, t) Selection.t =
  Field.scalar "uaBrowserFamily" "string" Field.(non_null named) Jsont.string
