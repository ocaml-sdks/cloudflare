(** The input object [AccountFilter_InputObject]. *)

open Graphql_select

type t = Types.account_filter_input_object

(** [make ()] is the input object with the fields given. *)
let make ~account_tag () : t =
  Input.make [ Input.field "accountTag" Jsont.string account_tag ]
