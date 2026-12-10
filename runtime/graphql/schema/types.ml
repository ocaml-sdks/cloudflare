(** The schema's types, with no values: the phantom types of its objects,
    interfaces and unions, its connections, enums, custom scalars and input
    objects. The modules of the types refer to each other through these, without
    recursive modules. *)

type query = Graphql_select.query
type mutation = Graphql_select.mutation

type any
(** The type of the identifiers that the schema does not tie to a type. *)

(* Objects, interfaces and unions. *)

type account_workers_invocations_adaptive
type account_workers_invocations_adaptive_avg
type account_workers_invocations_adaptive_confidence
type account_workers_invocations_adaptive_dimensions
type account_workers_invocations_adaptive_max
type account_workers_invocations_adaptive_min
type account_workers_invocations_adaptive_quantiles
type account_workers_invocations_adaptive_sum
type account_workers_invocations_adaptive_sum_confidence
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

type account_filter_input_object =
  [ `AccountFilter_InputObject ] Graphql_select.Input.t

type account_workers_invocations_adaptive_filter_input_object =
  [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ]
  Graphql_select.Input.t

type zone_filter_input_object =
  [ `ZoneFilter_InputObject ] Graphql_select.Input.t

type zone_http_requests1d_groups_filter_input_object =
  [ `ZoneHttpRequests1dGroupsFilter_InputObject ] Graphql_select.Input.t
