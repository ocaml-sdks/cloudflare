(** The schema's types, with no values: the phantom types of its objects,
    interfaces and unions, its connections, enums, custom scalars and input
    objects. The modules of the types refer to each other through these, without
    recursive modules. *)

type query = Graphql_select.query
type mutation = Graphql_select.mutation

type any
(** The type of the identifiers that the schema does not tie to a type. *)

(* Objects, interfaces and unions. *)

type account_ai_inference_adaptive_groups
type account_ai_inference_adaptive_groups_confidence
type account_ai_inference_adaptive_groups_dimensions
type account_ai_inference_adaptive_groups_sum
type account_ai_inference_adaptive_groups_sum_confidence
type account_d1_analytics_adaptive_groups
type account_d1_analytics_adaptive_groups_avg
type account_d1_analytics_adaptive_groups_confidence
type account_d1_analytics_adaptive_groups_dimensions
type account_d1_analytics_adaptive_groups_quantiles
type account_d1_analytics_adaptive_groups_sum
type account_d1_analytics_adaptive_groups_sum_confidence
type account_d1_storage_adaptive_groups
type account_d1_storage_adaptive_groups_dimensions
type account_d1_storage_adaptive_groups_max
type account_durable_objects_invocations_adaptive_groups
type account_durable_objects_invocations_adaptive_groups_avg
type account_durable_objects_invocations_adaptive_groups_confidence
type account_durable_objects_invocations_adaptive_groups_dimensions
type account_durable_objects_invocations_adaptive_groups_max
type account_durable_objects_invocations_adaptive_groups_min
type account_durable_objects_invocations_adaptive_groups_quantiles
type account_durable_objects_invocations_adaptive_groups_sum
type account_durable_objects_invocations_adaptive_groups_sum_confidence
type account_kv_operations_adaptive_groups
type account_kv_operations_adaptive_groups_avg
type account_kv_operations_adaptive_groups_confidence
type account_kv_operations_adaptive_groups_dimensions
type account_kv_operations_adaptive_groups_max
type account_kv_operations_adaptive_groups_min
type account_kv_operations_adaptive_groups_quantiles
type account_kv_operations_adaptive_groups_sum
type account_kv_operations_adaptive_groups_sum_confidence
type account_kv_storage_adaptive_groups
type account_kv_storage_adaptive_groups_dimensions
type account_kv_storage_adaptive_groups_max
type account_queue_backlog_adaptive_groups
type account_queue_backlog_adaptive_groups_avg
type account_queue_backlog_adaptive_groups_dimensions
type account_queue_message_operations_adaptive_groups
type account_queue_message_operations_adaptive_groups_avg
type account_queue_message_operations_adaptive_groups_confidence
type account_queue_message_operations_adaptive_groups_dimensions
type account_queue_message_operations_adaptive_groups_max
type account_queue_message_operations_adaptive_groups_sum
type account_queue_message_operations_adaptive_groups_sum_confidence
type account_r2_operations_adaptive_groups
type account_r2_operations_adaptive_groups_confidence
type account_r2_operations_adaptive_groups_dimensions
type account_r2_operations_adaptive_groups_quantiles
type account_r2_operations_adaptive_groups_sum
type account_r2_operations_adaptive_groups_sum_confidence
type account_r2_storage_adaptive_groups
type account_r2_storage_adaptive_groups_dimensions
type account_r2_storage_adaptive_groups_max
type account_workers_invocations_adaptive
type account_workers_invocations_adaptive_avg
type account_workers_invocations_adaptive_confidence
type account_workers_invocations_adaptive_dimensions
type account_workers_invocations_adaptive_max
type account_workers_invocations_adaptive_min
type account_workers_invocations_adaptive_quantiles
type account_workers_invocations_adaptive_sum
type account_workers_invocations_adaptive_sum_confidence
type account_workers_subrequests_adaptive_groups
type account_workers_subrequests_adaptive_groups_avg
type account_workers_subrequests_adaptive_groups_confidence
type account_workers_subrequests_adaptive_groups_dimensions
type account_workers_subrequests_adaptive_groups_quantiles
type account_workers_subrequests_adaptive_groups_sum
type account_workers_subrequests_adaptive_groups_sum_confidence
type confidence
type zone_http_requests1d_groups
type zone_http_requests1d_groups_avg
type zone_http_requests1d_groups_browser_map_elem
type zone_http_requests1d_groups_client_http_version_map_elem
type zone_http_requests1d_groups_client_http_version_map_elem_2
type zone_http_requests1d_groups_client_ssl_map_elem
type zone_http_requests1d_groups_client_ssl_map_elem_2
type zone_http_requests1d_groups_content_type_map_elem
type zone_http_requests1d_groups_country_map_elem
type zone_http_requests1d_groups_dimensions
type zone_http_requests1d_groups_ip_class_map_elem
type zone_http_requests1d_groups_response_status_map_elem
type zone_http_requests1d_groups_sum
type zone_http_requests1d_groups_threat_pathing_map_elem
type zone_http_requests1d_groups_uniq
type account
type viewer
type zone

(* Enums. *)

type account_ai_inference_adaptive_groups_order_by =
  [ `CostMetricName1_ASC
  | `CostMetricName1_DESC
  | `CostMetricName2_ASC
  | `CostMetricName2_DESC
  | `CostMetricValue1_ASC
  | `CostMetricValue1_DESC
  | `CostMetricValue2_ASC
  | `CostMetricValue2_DESC
  | `Count_ASC
  | `Count_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `ErrorCode_ASC
  | `ErrorCode_DESC
  | `InferenceTimeMs_ASC
  | `InferenceTimeMs_DESC
  | `ModelId_ASC
  | `ModelId_DESC
  | `ModelIsBeta_ASC
  | `ModelIsBeta_DESC
  | `Neurons_ASC
  | `Neurons_DESC
  | `RequestBytesIn_ASC
  | `RequestBytesIn_DESC
  | `RequestBytesOut_ASC
  | `RequestBytesOut_DESC
  | `RequestSource_ASC
  | `RequestSource_DESC
  | `Sum_totalAudioSeconds_ASC
  | `Sum_totalAudioSeconds_DESC
  | `Sum_totalCostMetricValue1_ASC
  | `Sum_totalCostMetricValue1_DESC
  | `Sum_totalCostMetricValue2_ASC
  | `Sum_totalCostMetricValue2_DESC
  | `Sum_totalInferenceSteps_ASC
  | `Sum_totalInferenceSteps_DESC
  | `Sum_totalInferenceTimeMs_ASC
  | `Sum_totalInferenceTimeMs_DESC
  | `Sum_totalInputLength_ASC
  | `Sum_totalInputLength_DESC
  | `Sum_totalInputTokens_ASC
  | `Sum_totalInputTokens_DESC
  | `Sum_totalNeurons_ASC
  | `Sum_totalNeurons_DESC
  | `Sum_totalOutputTokens_ASC
  | `Sum_totalOutputTokens_DESC
  | `Sum_totalProcessedPixels_ASC
  | `Sum_totalProcessedPixels_DESC
  | `Sum_totalProcessedTiles_ASC
  | `Sum_totalProcessedTiles_DESC
  | `Sum_totalRequestBytesIn_ASC
  | `Sum_totalRequestBytesIn_DESC
  | `Sum_totalRequestBytesOut_ASC
  | `Sum_totalRequestBytesOut_DESC
  | `Sum_totalTiles_ASC
  | `Sum_totalTiles_DESC
  | `Tag_ASC
  | `Tag_DESC
  | `Unknown of string ]

type account_d1_analytics_adaptive_groups_order_by =
  [ `Avg_queryBatchResponseBytes_ASC
  | `Avg_queryBatchResponseBytes_DESC
  | `Avg_queryBatchTimeMs_ASC
  | `Avg_queryBatchTimeMs_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `Count_ASC
  | `Count_DESC
  | `DatabaseId_ASC
  | `DatabaseId_DESC
  | `DatabaseRole_ASC
  | `DatabaseRole_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Quantiles_queryBatchResponseBytesP25_ASC
  | `Quantiles_queryBatchResponseBytesP25_DESC
  | `Quantiles_queryBatchResponseBytesP50_ASC
  | `Quantiles_queryBatchResponseBytesP50_DESC
  | `Quantiles_queryBatchResponseBytesP75_ASC
  | `Quantiles_queryBatchResponseBytesP75_DESC
  | `Quantiles_queryBatchResponseBytesP90_ASC
  | `Quantiles_queryBatchResponseBytesP90_DESC
  | `Quantiles_queryBatchResponseBytesP95_ASC
  | `Quantiles_queryBatchResponseBytesP95_DESC
  | `Quantiles_queryBatchResponseBytesP999_ASC
  | `Quantiles_queryBatchResponseBytesP999_DESC
  | `Quantiles_queryBatchResponseBytesP99_ASC
  | `Quantiles_queryBatchResponseBytesP99_DESC
  | `Quantiles_queryBatchTimeMsP25_ASC
  | `Quantiles_queryBatchTimeMsP25_DESC
  | `Quantiles_queryBatchTimeMsP50_ASC
  | `Quantiles_queryBatchTimeMsP50_DESC
  | `Quantiles_queryBatchTimeMsP75_ASC
  | `Quantiles_queryBatchTimeMsP75_DESC
  | `Quantiles_queryBatchTimeMsP90_ASC
  | `Quantiles_queryBatchTimeMsP90_DESC
  | `Quantiles_queryBatchTimeMsP95_ASC
  | `Quantiles_queryBatchTimeMsP95_DESC
  | `Quantiles_queryBatchTimeMsP999_ASC
  | `Quantiles_queryBatchTimeMsP999_DESC
  | `Quantiles_queryBatchTimeMsP99_ASC
  | `Quantiles_queryBatchTimeMsP99_DESC
  | `ServedByInstance_ASC
  | `ServedByInstance_DESC
  | `ServedByRegion_ASC
  | `ServedByRegion_DESC
  | `Sum_queryBatchResponseBytes_ASC
  | `Sum_queryBatchResponseBytes_DESC
  | `Sum_readQueries_ASC
  | `Sum_readQueries_DESC
  | `Sum_rowsRead_ASC
  | `Sum_rowsRead_DESC
  | `Sum_rowsWritten_ASC
  | `Sum_rowsWritten_DESC
  | `Sum_writeQueries_ASC
  | `Sum_writeQueries_DESC
  | `Unknown of string ]

type account_d1_storage_adaptive_groups_order_by =
  [ `DatabaseId_ASC
  | `DatabaseId_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Max_databaseSizeBytes_ASC
  | `Max_databaseSizeBytes_DESC
  | `Unknown of string ]

type account_durable_objects_invocations_adaptive_groups_order_by =
  [ `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `ColoCode_ASC
  | `ColoCode_DESC
  | `ConstantScriptId_ASC
  | `ConstantScriptId_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `EnvironmentName_ASC
  | `EnvironmentName_DESC
  | `IsPreview_ASC
  | `IsPreview_DESC
  | `Max_datetime_ASC
  | `Max_datetime_DESC
  | `Max_responseBodySize_ASC
  | `Max_responseBodySize_DESC
  | `Max_wallTime_ASC
  | `Max_wallTime_DESC
  | `Min_responseBodySize_ASC
  | `Min_responseBodySize_DESC
  | `Min_wallTime_ASC
  | `Min_wallTime_DESC
  | `Name_ASC
  | `Name_DESC
  | `NamespaceId_ASC
  | `NamespaceId_DESC
  | `ObjectId_ASC
  | `ObjectId_DESC
  | `PreviewConstantScriptId_ASC
  | `PreviewConstantScriptId_DESC
  | `PreviewSlug_ASC
  | `PreviewSlug_DESC
  | `Quantiles_cpuTimeP25_ASC
  | `Quantiles_cpuTimeP25_DESC
  | `Quantiles_cpuTimeP50_ASC
  | `Quantiles_cpuTimeP50_DESC
  | `Quantiles_cpuTimeP75_ASC
  | `Quantiles_cpuTimeP75_DESC
  | `Quantiles_cpuTimeP90_ASC
  | `Quantiles_cpuTimeP90_DESC
  | `Quantiles_cpuTimeP95_ASC
  | `Quantiles_cpuTimeP95_DESC
  | `Quantiles_cpuTimeP999_ASC
  | `Quantiles_cpuTimeP999_DESC
  | `Quantiles_cpuTimeP99_ASC
  | `Quantiles_cpuTimeP99_DESC
  | `Quantiles_responseBodySizeP25_ASC
  | `Quantiles_responseBodySizeP25_DESC
  | `Quantiles_responseBodySizeP50_ASC
  | `Quantiles_responseBodySizeP50_DESC
  | `Quantiles_responseBodySizeP75_ASC
  | `Quantiles_responseBodySizeP75_DESC
  | `Quantiles_responseBodySizeP90_ASC
  | `Quantiles_responseBodySizeP90_DESC
  | `Quantiles_responseBodySizeP95_ASC
  | `Quantiles_responseBodySizeP95_DESC
  | `Quantiles_responseBodySizeP999_ASC
  | `Quantiles_responseBodySizeP999_DESC
  | `Quantiles_responseBodySizeP99_ASC
  | `Quantiles_responseBodySizeP99_DESC
  | `Quantiles_wallTimeP25_ASC
  | `Quantiles_wallTimeP25_DESC
  | `Quantiles_wallTimeP50_ASC
  | `Quantiles_wallTimeP50_DESC
  | `Quantiles_wallTimeP75_ASC
  | `Quantiles_wallTimeP75_DESC
  | `Quantiles_wallTimeP90_ASC
  | `Quantiles_wallTimeP90_DESC
  | `Quantiles_wallTimeP95_ASC
  | `Quantiles_wallTimeP95_DESC
  | `Quantiles_wallTimeP999_ASC
  | `Quantiles_wallTimeP999_DESC
  | `Quantiles_wallTimeP99_ASC
  | `Quantiles_wallTimeP99_DESC
  | `ScriptName_ASC
  | `ScriptName_DESC
  | `ScriptVersion_ASC
  | `ScriptVersion_DESC
  | `StableId_ASC
  | `StableId_DESC
  | `Status_ASC
  | `Status_DESC
  | `Sum_errors_ASC
  | `Sum_errors_DESC
  | `Sum_requests_ASC
  | `Sum_requests_DESC
  | `Sum_responseBodySize_ASC
  | `Sum_responseBodySize_DESC
  | `Sum_wallTime_ASC
  | `Sum_wallTime_DESC
  | `Type_ASC
  | `Type_DESC
  | `Unknown of string ]

type account_kv_operations_adaptive_groups_order_by =
  [ `ActionType_ASC
  | `ActionType_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `ClientType_ASC
  | `ClientType_DESC
  | `Count_ASC
  | `Count_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Max_latencyMs_ASC
  | `Max_latencyMs_DESC
  | `Max_objectBytes_ASC
  | `Max_objectBytes_DESC
  | `Min_latencyMs_ASC
  | `Min_latencyMs_DESC
  | `Min_objectBytes_ASC
  | `Min_objectBytes_DESC
  | `NamespaceDeleted_ASC
  | `NamespaceDeleted_DESC
  | `NamespaceId_ASC
  | `NamespaceId_DESC
  | `Quantiles_latencyMsP25_ASC
  | `Quantiles_latencyMsP25_DESC
  | `Quantiles_latencyMsP50_ASC
  | `Quantiles_latencyMsP50_DESC
  | `Quantiles_latencyMsP75_ASC
  | `Quantiles_latencyMsP75_DESC
  | `Quantiles_latencyMsP90_ASC
  | `Quantiles_latencyMsP90_DESC
  | `Quantiles_latencyMsP95_ASC
  | `Quantiles_latencyMsP95_DESC
  | `Quantiles_latencyMsP999_ASC
  | `Quantiles_latencyMsP999_DESC
  | `Quantiles_latencyMsP99_ASC
  | `Quantiles_latencyMsP99_DESC
  | `ResponseStatusCode_ASC
  | `ResponseStatusCode_DESC
  | `Result_ASC
  | `Result_DESC
  | `Sum_objectBytes_ASC
  | `Sum_objectBytes_DESC
  | `Sum_requests_ASC
  | `Sum_requests_DESC
  | `Unknown of string ]

type account_kv_storage_adaptive_groups_order_by =
  [ `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Max_byteCount_ASC
  | `Max_byteCount_DESC
  | `Max_keyCount_ASC
  | `Max_keyCount_DESC
  | `NamespaceId_ASC
  | `NamespaceId_DESC
  | `Unknown of string ]

type account_queue_backlog_adaptive_groups_order_by =
  [ `Avg_bytes_ASC
  | `Avg_bytes_DESC
  | `Avg_messages_ASC
  | `Avg_messages_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `QueueId_ASC
  | `QueueId_DESC
  | `Unknown of string ]

type account_queue_message_operations_adaptive_groups_order_by =
  [ `ActionType_ASC
  | `ActionType_DESC
  | `Avg_lagTime_ASC
  | `Avg_lagTime_DESC
  | `Avg_retryCount_ASC
  | `Avg_retryCount_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `ConsumerType_ASC
  | `ConsumerType_DESC
  | `Count_ASC
  | `Count_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Max_messageSize_ASC
  | `Max_messageSize_DESC
  | `Outcome_ASC
  | `Outcome_DESC
  | `QueueId_ASC
  | `QueueId_DESC
  | `Sum_billableOperations_ASC
  | `Sum_billableOperations_DESC
  | `Sum_bytes_ASC
  | `Sum_bytes_DESC
  | `Unknown of string ]

type account_r2_operations_adaptive_groups_order_by =
  [ `ActionStatus_ASC
  | `ActionStatus_DESC
  | `ActionType_ASC
  | `ActionType_DESC
  | `BucketName_ASC
  | `BucketName_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `EyeballRegion_ASC
  | `EyeballRegion_DESC
  | `ObjectName_ASC
  | `ObjectName_DESC
  | `Quantiles_responseTimeMsP25_ASC
  | `Quantiles_responseTimeMsP25_DESC
  | `Quantiles_responseTimeMsP50_ASC
  | `Quantiles_responseTimeMsP50_DESC
  | `Quantiles_responseTimeMsP75_ASC
  | `Quantiles_responseTimeMsP75_DESC
  | `Quantiles_responseTimeMsP90_ASC
  | `Quantiles_responseTimeMsP90_DESC
  | `Quantiles_responseTimeMsP95_ASC
  | `Quantiles_responseTimeMsP95_DESC
  | `Quantiles_responseTimeMsP999_ASC
  | `Quantiles_responseTimeMsP999_DESC
  | `Quantiles_responseTimeMsP99_ASC
  | `Quantiles_responseTimeMsP99_DESC
  | `ResponseStatusCode_ASC
  | `ResponseStatusCode_DESC
  | `StorageClass_ASC
  | `StorageClass_DESC
  | `Sum_requests_ASC
  | `Sum_requests_DESC
  | `Sum_responseBytes_ASC
  | `Sum_responseBytes_DESC
  | `Sum_responseObjectSize_ASC
  | `Sum_responseObjectSize_DESC
  | `Unknown of string ]

type account_r2_storage_adaptive_groups_order_by =
  [ `BucketName_ASC
  | `BucketName_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `Max_metadataSize_ASC
  | `Max_metadataSize_DESC
  | `Max_objectCount_ASC
  | `Max_objectCount_DESC
  | `Max_payloadSize_ASC
  | `Max_payloadSize_DESC
  | `Max_uploadCount_ASC
  | `Max_uploadCount_DESC
  | `StorageClass_ASC
  | `StorageClass_DESC
  | `Unknown of string ]

type account_workers_invocations_adaptive_order_by =
  [ `ActorNamespaceId_ASC
  | `ActorNamespaceId_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `CacheStatus_ASC
  | `CacheStatus_DESC
  | `ColoCode_ASC
  | `ColoCode_DESC
  | `ConstantScriptId_ASC
  | `ConstantScriptId_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `DispatchNamespaceName_ASC
  | `DispatchNamespaceName_DESC
  | `EnvironmentName_ASC
  | `EnvironmentName_DESC
  | `EventType_ASC
  | `EventType_DESC
  | `HttpResponseStatus_ASC
  | `HttpResponseStatus_DESC
  | `IsDispatcher_ASC
  | `IsDispatcher_DESC
  | `IsPreview_ASC
  | `IsPreview_DESC
  | `Max_cpuTime_ASC
  | `Max_cpuTime_DESC
  | `Max_duration_ASC
  | `Max_duration_DESC
  | `Max_gcTimeUs_ASC
  | `Max_gcTimeUs_DESC
  | `Max_memoryUsageBytes_ASC
  | `Max_memoryUsageBytes_DESC
  | `Max_requestDuration_ASC
  | `Max_requestDuration_DESC
  | `Max_responseBodySize_ASC
  | `Max_responseBodySize_DESC
  | `Max_startupCpuTimeUs_ASC
  | `Max_startupCpuTimeUs_DESC
  | `Max_wallTime_ASC
  | `Max_wallTime_DESC
  | `Max_wasmMemoryBytes_ASC
  | `Max_wasmMemoryBytes_DESC
  | `Min_cpuTime_ASC
  | `Min_cpuTime_DESC
  | `Min_duration_ASC
  | `Min_duration_DESC
  | `Min_requestDuration_ASC
  | `Min_requestDuration_DESC
  | `Min_responseBodySize_ASC
  | `Min_responseBodySize_DESC
  | `Min_wallTime_ASC
  | `Min_wallTime_DESC
  | `PreviewConstantScriptId_ASC
  | `PreviewConstantScriptId_DESC
  | `PreviewSlug_ASC
  | `PreviewSlug_DESC
  | `Quantiles_cpuTimeP25_ASC
  | `Quantiles_cpuTimeP25_DESC
  | `Quantiles_cpuTimeP50_ASC
  | `Quantiles_cpuTimeP50_DESC
  | `Quantiles_cpuTimeP75_ASC
  | `Quantiles_cpuTimeP75_DESC
  | `Quantiles_cpuTimeP90_ASC
  | `Quantiles_cpuTimeP90_DESC
  | `Quantiles_cpuTimeP95_ASC
  | `Quantiles_cpuTimeP95_DESC
  | `Quantiles_cpuTimeP999_ASC
  | `Quantiles_cpuTimeP999_DESC
  | `Quantiles_cpuTimeP99_ASC
  | `Quantiles_cpuTimeP99_DESC
  | `Quantiles_durationP25_ASC
  | `Quantiles_durationP25_DESC
  | `Quantiles_durationP50_ASC
  | `Quantiles_durationP50_DESC
  | `Quantiles_durationP75_ASC
  | `Quantiles_durationP75_DESC
  | `Quantiles_durationP90_ASC
  | `Quantiles_durationP90_DESC
  | `Quantiles_durationP95_ASC
  | `Quantiles_durationP95_DESC
  | `Quantiles_durationP999_ASC
  | `Quantiles_durationP999_DESC
  | `Quantiles_durationP99_ASC
  | `Quantiles_durationP99_DESC
  | `Quantiles_gcTimeUsP25_ASC
  | `Quantiles_gcTimeUsP25_DESC
  | `Quantiles_gcTimeUsP50_ASC
  | `Quantiles_gcTimeUsP50_DESC
  | `Quantiles_gcTimeUsP75_ASC
  | `Quantiles_gcTimeUsP75_DESC
  | `Quantiles_gcTimeUsP90_ASC
  | `Quantiles_gcTimeUsP90_DESC
  | `Quantiles_gcTimeUsP95_ASC
  | `Quantiles_gcTimeUsP95_DESC
  | `Quantiles_gcTimeUsP999_ASC
  | `Quantiles_gcTimeUsP999_DESC
  | `Quantiles_gcTimeUsP99_ASC
  | `Quantiles_gcTimeUsP99_DESC
  | `Quantiles_memoryUsageBytesP25_ASC
  | `Quantiles_memoryUsageBytesP25_DESC
  | `Quantiles_memoryUsageBytesP50_ASC
  | `Quantiles_memoryUsageBytesP50_DESC
  | `Quantiles_memoryUsageBytesP75_ASC
  | `Quantiles_memoryUsageBytesP75_DESC
  | `Quantiles_memoryUsageBytesP90_ASC
  | `Quantiles_memoryUsageBytesP90_DESC
  | `Quantiles_memoryUsageBytesP95_ASC
  | `Quantiles_memoryUsageBytesP95_DESC
  | `Quantiles_memoryUsageBytesP999_ASC
  | `Quantiles_memoryUsageBytesP999_DESC
  | `Quantiles_memoryUsageBytesP99_ASC
  | `Quantiles_memoryUsageBytesP99_DESC
  | `Quantiles_requestDurationP25_ASC
  | `Quantiles_requestDurationP25_DESC
  | `Quantiles_requestDurationP50_ASC
  | `Quantiles_requestDurationP50_DESC
  | `Quantiles_requestDurationP75_ASC
  | `Quantiles_requestDurationP75_DESC
  | `Quantiles_requestDurationP90_ASC
  | `Quantiles_requestDurationP90_DESC
  | `Quantiles_requestDurationP95_ASC
  | `Quantiles_requestDurationP95_DESC
  | `Quantiles_requestDurationP999_ASC
  | `Quantiles_requestDurationP999_DESC
  | `Quantiles_requestDurationP99_ASC
  | `Quantiles_requestDurationP99_DESC
  | `Quantiles_responseBodySizeP25_ASC
  | `Quantiles_responseBodySizeP25_DESC
  | `Quantiles_responseBodySizeP50_ASC
  | `Quantiles_responseBodySizeP50_DESC
  | `Quantiles_responseBodySizeP75_ASC
  | `Quantiles_responseBodySizeP75_DESC
  | `Quantiles_responseBodySizeP90_ASC
  | `Quantiles_responseBodySizeP90_DESC
  | `Quantiles_responseBodySizeP95_ASC
  | `Quantiles_responseBodySizeP95_DESC
  | `Quantiles_responseBodySizeP999_ASC
  | `Quantiles_responseBodySizeP999_DESC
  | `Quantiles_responseBodySizeP99_ASC
  | `Quantiles_responseBodySizeP99_DESC
  | `Quantiles_startupCpuTimeUsP25_ASC
  | `Quantiles_startupCpuTimeUsP25_DESC
  | `Quantiles_startupCpuTimeUsP50_ASC
  | `Quantiles_startupCpuTimeUsP50_DESC
  | `Quantiles_startupCpuTimeUsP75_ASC
  | `Quantiles_startupCpuTimeUsP75_DESC
  | `Quantiles_startupCpuTimeUsP90_ASC
  | `Quantiles_startupCpuTimeUsP90_DESC
  | `Quantiles_startupCpuTimeUsP95_ASC
  | `Quantiles_startupCpuTimeUsP95_DESC
  | `Quantiles_startupCpuTimeUsP999_ASC
  | `Quantiles_startupCpuTimeUsP999_DESC
  | `Quantiles_startupCpuTimeUsP99_ASC
  | `Quantiles_startupCpuTimeUsP99_DESC
  | `Quantiles_wallTimeP25_ASC
  | `Quantiles_wallTimeP25_DESC
  | `Quantiles_wallTimeP50_ASC
  | `Quantiles_wallTimeP50_DESC
  | `Quantiles_wallTimeP75_ASC
  | `Quantiles_wallTimeP75_DESC
  | `Quantiles_wallTimeP90_ASC
  | `Quantiles_wallTimeP90_DESC
  | `Quantiles_wallTimeP95_ASC
  | `Quantiles_wallTimeP95_DESC
  | `Quantiles_wallTimeP999_ASC
  | `Quantiles_wallTimeP999_DESC
  | `Quantiles_wallTimeP99_ASC
  | `Quantiles_wallTimeP99_DESC
  | `Quantiles_wasmMemoryBytesP25_ASC
  | `Quantiles_wasmMemoryBytesP25_DESC
  | `Quantiles_wasmMemoryBytesP50_ASC
  | `Quantiles_wasmMemoryBytesP50_DESC
  | `Quantiles_wasmMemoryBytesP75_ASC
  | `Quantiles_wasmMemoryBytesP75_DESC
  | `Quantiles_wasmMemoryBytesP90_ASC
  | `Quantiles_wasmMemoryBytesP90_DESC
  | `Quantiles_wasmMemoryBytesP95_ASC
  | `Quantiles_wasmMemoryBytesP95_DESC
  | `Quantiles_wasmMemoryBytesP999_ASC
  | `Quantiles_wasmMemoryBytesP999_DESC
  | `Quantiles_wasmMemoryBytesP99_ASC
  | `Quantiles_wasmMemoryBytesP99_DESC
  | `ScriptName_ASC
  | `ScriptName_DESC
  | `ScriptTag_ASC
  | `ScriptTag_DESC
  | `ScriptVersion_ASC
  | `ScriptVersion_DESC
  | `StableId_ASC
  | `StableId_DESC
  | `Status_ASC
  | `Status_DESC
  | `Sum_clientDisconnects_ASC
  | `Sum_clientDisconnects_DESC
  | `Sum_cpuTimeUs_ASC
  | `Sum_cpuTimeUs_DESC
  | `Sum_duration_ASC
  | `Sum_duration_DESC
  | `Sum_errors_ASC
  | `Sum_errors_DESC
  | `Sum_fullGcCount_ASC
  | `Sum_fullGcCount_DESC
  | `Sum_gcTimeUs_ASC
  | `Sum_gcTimeUs_DESC
  | `Sum_requestDuration_ASC
  | `Sum_requestDuration_DESC
  | `Sum_requests_ASC
  | `Sum_requests_DESC
  | `Sum_responseBodySize_ASC
  | `Sum_responseBodySize_DESC
  | `Sum_startupCpuTimeUs_ASC
  | `Sum_startupCpuTimeUs_DESC
  | `Sum_subrequests_ASC
  | `Sum_subrequests_DESC
  | `Sum_wallTime_ASC
  | `Sum_wallTime_DESC
  | `UsageModel_ASC
  | `UsageModel_DESC
  | `Unknown of string ]

type account_workers_subrequests_adaptive_groups_order_by =
  [ `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `CacheStatus_ASC
  | `CacheStatus_DESC
  | `ColoCode_ASC
  | `ColoCode_DESC
  | `ConstantScriptId_ASC
  | `ConstantScriptId_DESC
  | `Date_ASC
  | `Date_DESC
  | `DatetimeFifteenMinutes_ASC
  | `DatetimeFifteenMinutes_DESC
  | `DatetimeFiveMinutes_ASC
  | `DatetimeFiveMinutes_DESC
  | `DatetimeHour_ASC
  | `DatetimeHour_DESC
  | `DatetimeMinute_ASC
  | `DatetimeMinute_DESC
  | `DatetimeSixHours_ASC
  | `DatetimeSixHours_DESC
  | `Datetime_ASC
  | `Datetime_DESC
  | `EnvironmentName_ASC
  | `EnvironmentName_DESC
  | `Hostname_ASC
  | `Hostname_DESC
  | `HttpResponseStatus_ASC
  | `HttpResponseStatus_DESC
  | `IsPreview_ASC
  | `IsPreview_DESC
  | `PreviewConstantScriptId_ASC
  | `PreviewConstantScriptId_DESC
  | `PreviewSlug_ASC
  | `PreviewSlug_DESC
  | `Quantiles_timeToResponseDrainedUsP25_ASC
  | `Quantiles_timeToResponseDrainedUsP25_DESC
  | `Quantiles_timeToResponseDrainedUsP50_ASC
  | `Quantiles_timeToResponseDrainedUsP50_DESC
  | `Quantiles_timeToResponseDrainedUsP75_ASC
  | `Quantiles_timeToResponseDrainedUsP75_DESC
  | `Quantiles_timeToResponseDrainedUsP90_ASC
  | `Quantiles_timeToResponseDrainedUsP90_DESC
  | `Quantiles_timeToResponseDrainedUsP95_ASC
  | `Quantiles_timeToResponseDrainedUsP95_DESC
  | `Quantiles_timeToResponseDrainedUsP999_ASC
  | `Quantiles_timeToResponseDrainedUsP999_DESC
  | `Quantiles_timeToResponseDrainedUsP99_ASC
  | `Quantiles_timeToResponseDrainedUsP99_DESC
  | `Quantiles_timeToResponseUsP25_ASC
  | `Quantiles_timeToResponseUsP25_DESC
  | `Quantiles_timeToResponseUsP50_ASC
  | `Quantiles_timeToResponseUsP50_DESC
  | `Quantiles_timeToResponseUsP75_ASC
  | `Quantiles_timeToResponseUsP75_DESC
  | `Quantiles_timeToResponseUsP90_ASC
  | `Quantiles_timeToResponseUsP90_DESC
  | `Quantiles_timeToResponseUsP95_ASC
  | `Quantiles_timeToResponseUsP95_DESC
  | `Quantiles_timeToResponseUsP999_ASC
  | `Quantiles_timeToResponseUsP999_DESC
  | `Quantiles_timeToResponseUsP99_ASC
  | `Quantiles_timeToResponseUsP99_DESC
  | `RequestOutcome_ASC
  | `RequestOutcome_DESC
  | `ScriptName_ASC
  | `ScriptName_DESC
  | `ScriptTag_ASC
  | `ScriptTag_DESC
  | `ScriptVersion_ASC
  | `ScriptVersion_DESC
  | `StableId_ASC
  | `StableId_DESC
  | `Sum_requestBodySizeUncached_ASC
  | `Sum_requestBodySizeUncached_DESC
  | `Sum_requestBodySize_ASC
  | `Sum_requestBodySize_DESC
  | `Sum_responseBodySize_ASC
  | `Sum_responseBodySize_DESC
  | `Sum_subrequests_ASC
  | `Sum_subrequests_DESC
  | `Sum_timeToResponseDrainedUs_ASC
  | `Sum_timeToResponseDrainedUs_DESC
  | `Sum_timeToResponseUs_ASC
  | `Sum_timeToResponseUs_DESC
  | `UsageModel_ASC
  | `UsageModel_DESC
  | `Unknown of string ]

type zone_http_requests1d_groups_order_by =
  [ `Avg_bytes_ASC
  | `Avg_bytes_DESC
  | `Avg_edgeRequestBytes_ASC
  | `Avg_edgeRequestBytes_DESC
  | `Avg_sampleInterval_ASC
  | `Avg_sampleInterval_DESC
  | `Date_ASC
  | `Date_DESC
  | `Sum_bytes_ASC
  | `Sum_bytes_DESC
  | `Sum_cachedBytes_ASC
  | `Sum_cachedBytes_DESC
  | `Sum_cachedRequests_ASC
  | `Sum_cachedRequests_DESC
  | `Sum_edgeRequestBytes_ASC
  | `Sum_edgeRequestBytes_DESC
  | `Sum_encryptedBytes_ASC
  | `Sum_encryptedBytes_DESC
  | `Sum_encryptedRequests_ASC
  | `Sum_encryptedRequests_DESC
  | `Sum_pageViews_ASC
  | `Sum_pageViews_DESC
  | `Sum_requests_ASC
  | `Sum_requests_DESC
  | `Sum_threats_ASC
  | `Sum_threats_DESC
  | `Uniq_uniques_ASC
  | `Uniq_uniques_DESC
  | `Unknown of string ]

(* Input objects. *)

type account_ai_inference_adaptive_groups_filter_input_object =
  [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t

type account_d1_analytics_adaptive_groups_filter_input_object =
  [ `AccountD1AnalyticsAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t

type account_d1_storage_adaptive_groups_filter_input_object =
  [ `AccountD1StorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t

type account_durable_objects_invocations_adaptive_groups_filter_input_object =
  [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type account_filter_input_object =
  [ `AccountFilter_InputObject ] Graphql_select.Input.t

type account_kv_operations_adaptive_groups_filter_input_object =
  [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type account_kv_storage_adaptive_groups_filter_input_object =
  [ `AccountKvStorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t

type account_queue_backlog_adaptive_groups_filter_input_object =
  [ `AccountQueueBacklogAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type account_queue_message_operations_adaptive_groups_filter_input_object =
  [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type account_r2_operations_adaptive_groups_filter_input_object =
  [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type account_r2_storage_adaptive_groups_filter_input_object =
  [ `AccountR2StorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t

type account_workers_invocations_adaptive_filter_input_object =
  [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ]
  Graphql_select.Input.t

type account_workers_subrequests_adaptive_groups_filter_input_object =
  [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t

type zone_filter_input_object =
  [ `ZoneFilter_InputObject ] Graphql_select.Input.t

type zone_http_requests1d_groups_filter_input_object =
  [ `ZoneHttpRequests1dGroupsFilter_InputObject ] Graphql_select.Input.t
