(** The input object [ZoneFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ?zone_tag ?zone_tag_gt ?zone_tag_in () : t =
  Input.make
    [
      Input.opt "zoneTag" Jsont.string zone_tag;
      Input.opt "zoneTag_gt" Jsont.string zone_tag_gt;
      Input.opt "zoneTag_in" (Jsont.list Jsont.string) zone_tag_in;
    ]

(** [clear_zone_tag t] is [t] with [zoneTag] set to [null]. *)
let clear_zone_tag (t : t) : t = Input.clear "zoneTag" t

(** [clear_zone_tag_gt t] is [t] with [zoneTag_gt] set to [null]. *)
let clear_zone_tag_gt (t : t) : t = Input.clear "zoneTag_gt" t

(** [clear_zone_tag_in t] is [t] with [zoneTag_in] set to [null]. *)
let clear_zone_tag_in (t : t) : t = Input.clear "zoneTag_in" t
