(** The object type [account]. *)

open Graphql_select

type t = Types.account

let account_tag : (string, t) Selection.t =
  Field.scalar "accountTag" "string" Field.(non_null named) Jsont.string

(** Aggregated AI Inference logs with adaptive sampling *)
let ai_inference_adaptive_groups
    ~(filter : Types.account_ai_inference_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_ai_inference_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "aiInferenceAdaptiveGroups" "AccountAiInferenceAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountAiInferenceAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountAiInferenceAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_ai_inference_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Aggregated D1 analytics with adaptive sampling *)
let d1_analytics_adaptive_groups
    ~(filter : Types.account_d1_analytics_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_d1_analytics_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "d1AnalyticsAdaptiveGroups" "AccountD1AnalyticsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountD1AnalyticsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountD1AnalyticsAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_d1_analytics_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** D1 storage with adaptive sampling *)
let d1_storage_adaptive_groups
    ~(filter : Types.account_d1_storage_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_d1_storage_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "d1StorageAdaptiveGroups" "AccountD1StorageAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountD1StorageAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountD1StorageAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_d1_storage_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Durable Objects invocations with adaptive sampling *)
let durable_objects_invocations_adaptive_groups
    ~(filter :
       Types
       .account_durable_objects_invocations_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ( 'a,
        Types.account_durable_objects_invocations_adaptive_groups )
      Selection.t) : ('a list, t) Selection.t =
  Field.obj "durableObjectsInvocationsAdaptiveGroups"
    "AccountDurableObjectsInvocationsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy"
          "[AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy!]"
          (Jsont.list
             Account_durable_objects_invocations_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** KV operations data with adaptive sampling *)
let kv_operations_adaptive_groups
    ~(filter : Types.account_kv_operations_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_kv_operations_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "kvOperationsAdaptiveGroups" "AccountKvOperationsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountKvOperationsAdaptiveGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountKvOperationsAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_kv_operations_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** KV stored data with adaptive sampling *)
let kv_storage_adaptive_groups
    ~(filter : Types.account_kv_storage_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_kv_storage_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "kvStorageAdaptiveGroups" "AccountKvStorageAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountKvStorageAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountKvStorageAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_kv_storage_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Beta. Queue backlog data with adaptive sampling. Queues that are not being
    written to, or read from, will not return data, even if they have a backlog.
*)
let queue_backlog_adaptive_groups
    ~(filter : Types.account_queue_backlog_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_queue_backlog_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "queueBacklogAdaptiveGroups" "AccountQueueBacklogAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountQueueBacklogAdaptiveGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountQueueBacklogAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_queue_backlog_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Beta. Queue message operation data with adaptive sampling *)
let queue_message_operations_adaptive_groups
    ~(filter :
       Types
       .account_queue_message_operations_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ('a, Types.account_queue_message_operations_adaptive_groups) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "queueMessageOperationsAdaptiveGroups"
    "AccountQueueMessageOperationsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy"
          "[AccountQueueMessageOperationsAdaptiveGroupsOrderBy!]"
          (Jsont.list
             Account_queue_message_operations_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Beta. R2 operations with adaptive sampling *)
let r2_operations_adaptive_groups
    ~(filter : Types.account_r2_operations_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_r2_operations_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "r2OperationsAdaptiveGroups" "AccountR2OperationsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountR2OperationsAdaptiveGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountR2OperationsAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_r2_operations_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

(** Beta. R2 storage with adaptive sampling *)
let r2_storage_adaptive_groups
    ~(filter : Types.account_r2_storage_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_r2_storage_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "r2StorageAdaptiveGroups" "AccountR2StorageAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountR2StorageAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountR2StorageAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_r2_storage_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel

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

(** Beta. Workers subrequests with adaptive sampling *)
let workers_subrequests_adaptive_groups
    ~(filter :
       Types.account_workers_subrequests_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_workers_subrequests_adaptive_groups) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "workersSubrequestsAdaptiveGroups"
    "AccountWorkersSubrequestsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountWorkersSubrequestsAdaptiveGroupsOrderBy!]"
          (Jsont.list Account_workers_subrequests_adaptive_groups_order_by.jsont)
          order_by;
      ]
    sel
