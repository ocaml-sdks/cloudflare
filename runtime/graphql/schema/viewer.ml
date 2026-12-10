(** The object type [viewer]. *)

open Graphql_select

type t = Types.viewer

let accounts ?filter (sel : ('a, Types.account) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "accounts" "account"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.opt "filter" "AccountFilter_InputObject" Input.jsont
          (filter : Types.account_filter_input_object option);
      ]
    sel

let budget : (int64, t) Selection.t =
  Field.scalar "budget" "uint64" Field.(non_null named) Scalar.int

let zones ?filter ?limit (sel : ('a, Types.zone) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "zones" "zone"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.opt "filter" "ZoneFilter_InputObject" Input.jsont
          (filter : Types.zone_filter_input_object option);
        Field.opt "limit" "uint64" Scalar.small_int limit;
      ]
    sel
