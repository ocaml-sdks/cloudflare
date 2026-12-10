(** The object type [account]. *)

open Graphql_select

type t = Types.account

let account_tag : (string, t) Selection.t =
  Field.scalar "accountTag" "string" Field.(non_null named) Jsont.string

(** Beta. Workers invocations with adaptive sampling *)
let workers_invocations_adaptive
    ~(filter : Types.account_workers_invocations_adaptive_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_workers_invocations_adaptive) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "workersInvocationsAdaptive" "AccountWorkersInvocationsAdaptive"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountWorkersInvocationsAdaptiveFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountWorkersInvocationsAdaptiveOrderBy!]"
          (Jsont.list Account_workers_invocations_adaptive_order_by.jsont)
          order_by;
      ]
    sel
