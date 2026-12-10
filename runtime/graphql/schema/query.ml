(** The root of queries, [Query]. *)

open Graphql_select
include Graphql_select.Query

let cost : (int64, Types.query) Selection.t =
  Field.scalar "cost" "uint64" Field.(non_null named) Scalar.int

let viewer (sel : ('a, Types.viewer) Selection.t) :
    ('a option, Types.query) Selection.t =
  Field.obj "viewer" "viewer" Field.named sel
