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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Aggregated Browser Run API events with adaptive sampling *)
let browser_rendering_api_adaptive_groups
    ~(filter :
       Types.account_browser_rendering_api_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ('a, Types.account_browser_rendering_api_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "browserRenderingApiAdaptiveGroups"
    "AccountBrowserRenderingApiAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountBrowserRenderingApiAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Metrics for Cloudchamber applications and deployments *)
let containers_metrics_adaptive_groups
    ~(filter :
       Types.account_containers_metrics_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_containers_metrics_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "containersMetricsAdaptiveGroups"
    "AccountContainersMetricsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountContainersMetricsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountContainersMetricsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** D1 query metrics with adaptive sampling *)
let d1_queries_adaptive_groups
    ~(filter : Types.account_d1_queries_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_d1_queries_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "d1QueriesAdaptiveGroups" "AccountD1QueriesAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountD1QueriesAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountD1QueriesAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Durable Objects periodic metrics *)
let durable_objects_periodic_groups
    ~(filter :
       Types.account_durable_objects_periodic_groups_filter_input_object) ~limit
    ?order_by
    (sel : ('a, Types.account_durable_objects_periodic_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "durableObjectsPeriodicGroups" "AccountDurableObjectsPeriodicGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountDurableObjectsPeriodicGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountDurableObjectsPeriodicGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Storage metrics for SQL-backed Durable Objects. *)
let durable_objects_sql_storage_groups
    ~(filter :
       Types.account_durable_objects_sql_storage_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_durable_objects_sql_storage_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "durableObjectsSqlStorageGroups"
    "AccountDurableObjectsSqlStorageGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountDurableObjectsSqlStorageGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountDurableObjectsSqlStorageGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Durable Objects storage metrics *)
let durable_objects_storage_groups
    ~(filter : Types.account_durable_objects_storage_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_durable_objects_storage_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "durableObjectsStorageGroups" "AccountDurableObjectsStorageGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountDurableObjectsStorageGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountDurableObjectsStorageGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Aggregated email sending logs for all zones in an account, with adaptive
    sampling *)
let email_sending_adaptive_groups
    ~(filter : Types.account_email_sending_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_email_sending_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "emailSendingAdaptiveGroups" "AccountEmailSendingAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountEmailSendingAdaptiveGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountEmailSendingAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Hyperdrive query events with adaptive sampling. *)
let hyperdrive_queries_adaptive_groups
    ~(filter :
       Types.account_hyperdrive_queries_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_hyperdrive_queries_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "hyperdriveQueriesAdaptiveGroups"
    "AccountHyperdriveQueriesAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountHyperdriveQueriesAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** A high-level summary of Cloudflare Images served to end users. *)
let images_requests_adaptive_groups
    ~(filter :
       Types.account_images_requests_adaptive_groups_filter_input_object) ~limit
    ?order_by
    (sel : ('a, Types.account_images_requests_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "imagesRequestsAdaptiveGroups" "AccountImagesRequestsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountImagesRequestsAdaptiveGroupsFilter_InputObject!" Input.jsont
          filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountImagesRequestsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Beta. Queue consumer metrics with adaptive sampling. Inactive queues will
    not return data. *)
let queue_consumer_metrics_adaptive_groups
    ~(filter :
       Types.account_queue_consumer_metrics_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ('a, Types.account_queue_consumer_metrics_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "queueConsumerMetricsAdaptiveGroups"
    "AccountQueueConsumerMetricsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountQueueConsumerMetricsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy"
          "[AccountQueueConsumerMetricsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Vectorize queries with adaptive sampling *)
let vectorize_v2_queries_adaptive_groups
    ~(filter :
       Types.account_vectorize_v2_queries_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_vectorize_v2_queries_adaptive_groups) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "vectorizeV2QueriesAdaptiveGroups"
    "AccountVectorizeV2QueriesAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountVectorizeV2QueriesAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Vectorize storage with adaptive sampling *)
let vectorize_v2_storage_adaptive_groups
    ~(filter :
       Types.account_vectorize_v2_storage_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_vectorize_v2_storage_adaptive_groups) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "vectorizeV2StorageAdaptiveGroups"
    "AccountVectorizeV2StorageAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountVectorizeV2StorageAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountVectorizeV2StorageAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Beta. Custom Events with adaptive sampling *)
let workers_analytics_engine_adaptive_groups
    ~(filter :
       Types
       .account_workers_analytics_engine_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel :
      ('a, Types.account_workers_analytics_engine_adaptive_groups) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "workersAnalyticsEngineAdaptiveGroups"
    "AccountWorkersAnalyticsEngineAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter"
          "AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy"
          "[AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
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
          (Jsont.list Order.jsont) order_by;
      ]
    sel

(** Workflows analytics *)
let workflows_adaptive_groups
    ~(filter : Types.account_workflows_adaptive_groups_filter_input_object)
    ~limit ?order_by
    (sel : ('a, Types.account_workflows_adaptive_groups) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "workflowsAdaptiveGroups" "AccountWorkflowsAdaptiveGroups"
    Field.(non_null (list (non_null named)))
    ~args:
      [
        Field.arg "filter" "AccountWorkflowsAdaptiveGroupsFilter_InputObject!"
          Input.jsont filter;
        Field.arg "limit" "uint64!" Scalar.small_int limit;
        Field.opt "orderBy" "[AccountWorkflowsAdaptiveGroupsOrderBy!]"
          (Jsont.list Order.jsont) order_by;
      ]
    sel
