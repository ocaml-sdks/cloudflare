(** The object type [AccountVectorizeV2QueriesAdaptiveGroups].

    Vectorize queries with adaptive sampling *)

open Graphql_select

type t = Types.account_vectorize_v2_queries_adaptive_groups

(** The average value for a metric per dimension *)
let avg
    (sel :
      ('a, Types.account_vectorize_v2_queries_adaptive_groups_avg) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "avg" "AccountVectorizeV2QueriesAdaptiveGroupsAvg" Field.named sel

(** Returns confidence intervals for adaptive sampling estimates. The level
    argument must be between 0.5 and 0.99. *)
let confidence ~level
    (sel :
      ( 'a,
        Types.account_vectorize_v2_queries_adaptive_groups_confidence )
      Selection.t) : ('a, t) Selection.t =
  Field.obj "confidence" "AccountVectorizeV2QueriesAdaptiveGroupsConfidence"
    Field.(non_null named)
    ~args:[ Field.arg "level" "float64!" Jsont.number level ]
    sel

(** Total number of Vectorize queries *)
let count : (int64, t) Selection.t =
  Field.scalar "count" "uint64" Field.(non_null named) Scalar.int

(** List of dimensions to group by *)
let dimensions
    (sel :
      ( 'a,
        Types.account_vectorize_v2_queries_adaptive_groups_dimensions )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "dimensions" "AccountVectorizeV2QueriesAdaptiveGroupsDimensions"
    Field.named sel

(** Quantiles of a metric per dimension *)
let quantiles
    (sel :
      ( 'a,
        Types.account_vectorize_v2_queries_adaptive_groups_quantiles )
      Selection.t) : ('a option, t) Selection.t =
  Field.obj "quantiles" "AccountVectorizeV2QueriesAdaptiveGroupsQuantiles"
    Field.named sel

(** The sum of values for a metric per dimension *)
let sum
    (sel :
      ('a, Types.account_vectorize_v2_queries_adaptive_groups_sum) Selection.t)
    : ('a option, t) Selection.t =
  Field.obj "sum" "AccountVectorizeV2QueriesAdaptiveGroupsSum" Field.named sel
