(** The object type [AccountR2StorageAdaptiveGroups].

    Beta. R2 storage with adaptive sampling *)

open Graphql_select

type t = Types.account_r2_storage_adaptive_groups

(** List of dimensions to group by *)
let dimensions
    (sel :
      ('a, Types.account_r2_storage_adaptive_groups_dimensions) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountR2StorageAdaptiveGroupsDimensions" Field.named
    sel

(** The max of values for a metric per dimension *)
let max (sel : ('a, Types.account_r2_storage_adaptive_groups_max) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "max" "AccountR2StorageAdaptiveGroupsMax" Field.named sel
