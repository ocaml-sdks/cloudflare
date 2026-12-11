(** The object type [AccountDurableObjectsSqlStorageGroups].

    Storage metrics for SQL-backed Durable Objects. *)

open Graphql_select

type t = Types.account_durable_objects_sql_storage_groups

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_durable_objects_sql_storage_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountDurableObjectsSqlStorageGroupsDimensions"
    Field.named sel

(** The max value for a metric *)
let max
    (sel :
      ('a, Types.account_durable_objects_sql_storage_groups_max) Selection.t) :
    ('a option, t) Selection.t =
  Field.obj "max" "AccountDurableObjectsSqlStorageGroupsMax" Field.named sel
