(** The input object [ZoneFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_filter_input_object

(** [make ()] is the input object with the fields given.

    A field whose argument is not given is left out of the object. To send it as
    [null] instead, pass the object to the field's [clear_] function:
    [make () |> clear_zone_tag]. The two differ: a mutation that updates an
    object often keeps a value whose field is left out, and erases one whose
    field is [null]. *)
let make ?zone_tag ?zone_tag_gt ?zone_tag_in () : t =
  Input.make
    [
      Input.opt "zoneTag" Jsont.string zone_tag;
      Input.opt "zoneTag_gt" Jsont.string zone_tag_gt;
      Input.opt "zoneTag_in" (Jsont.list Jsont.string) zone_tag_in;
    ]

(** [clear_zone_tag t] is [t] with the field [zoneTag] set to [null], whatever
    [make] gave it. This is not the same as leaving [~zone_tag] out of [make]:
    see {!make}. *)
let clear_zone_tag (t : t) : t = Input.clear "zoneTag" t

(** [clear_zone_tag_gt t] is [t] with the field [zoneTag_gt] set to [null],
    whatever [make] gave it. This is not the same as leaving [~zone_tag_gt] out
    of [make]: see {!make}. *)
let clear_zone_tag_gt (t : t) : t = Input.clear "zoneTag_gt" t

(** [clear_zone_tag_in t] is [t] with the field [zoneTag_in] set to [null],
    whatever [make] gave it. This is not the same as leaving [~zone_tag_in] out
    of [make]: see {!make}. *)
let clear_zone_tag_in (t : t) : t = Input.clear "zoneTag_in" t
