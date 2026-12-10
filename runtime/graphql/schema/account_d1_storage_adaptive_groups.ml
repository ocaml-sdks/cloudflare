(** The object type [AccountD1StorageAdaptiveGroups].

    D1 storage with adaptive sampling *)

open Graphql_select

type t = Types.account_d1_storage_adaptive_groups

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_d1_storage_adaptive_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountD1StorageAdaptiveGroupsDimensions" Field.named
    sel

(** The max of values for a metric per dimension *)
let max (sel : ('a, Types.account_d1_storage_adaptive_groups_max) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "max" "AccountD1StorageAdaptiveGroupsMax" Field.named sel
