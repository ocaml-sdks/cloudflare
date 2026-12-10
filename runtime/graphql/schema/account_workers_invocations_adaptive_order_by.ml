(** The enum [AccountWorkersInvocationsAdaptiveOrderBy].

    - [`ActorNamespaceId_ASC]: actorNamespaceId ascending
    - [`ActorNamespaceId_DESC]: actorNamespaceId descending
    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
    - [`CacheStatus_ASC]: cacheStatus ascending
    - [`CacheStatus_DESC]: cacheStatus descending
    - [`ColoCode_ASC]: coloCode ascending
    - [`ColoCode_DESC]: coloCode descending
    - [`ConstantScriptId_ASC]: constantScriptId ascending
    - [`ConstantScriptId_DESC]: constantScriptId descending
    - [`Date_ASC]: date ascending
    - [`Date_DESC]: date descending
    - [`DatetimeFifteenMinutes_ASC]: datetimeFifteenMinutes ascending
    - [`DatetimeFifteenMinutes_DESC]: datetimeFifteenMinutes descending
    - [`DatetimeFiveMinutes_ASC]: datetimeFiveMinutes ascending
    - [`DatetimeFiveMinutes_DESC]: datetimeFiveMinutes descending
    - [`DatetimeHour_ASC]: datetimeHour ascending
    - [`DatetimeHour_DESC]: datetimeHour descending
    - [`DatetimeMinute_ASC]: datetimeMinute ascending
    - [`DatetimeMinute_DESC]: datetimeMinute descending
    - [`DatetimeSixHours_ASC]: datetimeSixHours ascending
    - [`DatetimeSixHours_DESC]: datetimeSixHours descending
    - [`Datetime_ASC]: datetime ascending
    - [`Datetime_DESC]: datetime descending
    - [`DispatchNamespaceName_ASC]: dispatchNamespaceName ascending
    - [`DispatchNamespaceName_DESC]: dispatchNamespaceName descending
    - [`EnvironmentName_ASC]: environmentName ascending
    - [`EnvironmentName_DESC]: environmentName descending
    - [`EventType_ASC]: eventType ascending
    - [`EventType_DESC]: eventType descending
    - [`HttpResponseStatus_ASC]: httpResponseStatus ascending
    - [`HttpResponseStatus_DESC]: httpResponseStatus descending
    - [`IsDispatcher_ASC]: isDispatcher ascending
    - [`IsDispatcher_DESC]: isDispatcher descending
    - [`IsPreview_ASC]: isPreview ascending
    - [`IsPreview_DESC]: isPreview descending
    - [`Max_cpuTime_ASC]: max(cpuTime) ascending
    - [`Max_cpuTime_DESC]: max(cpuTime) descending
    - [`Max_duration_ASC]: max(duration) ascending
    - [`Max_duration_DESC]: max(duration) descending
    - [`Max_gcTimeUs_ASC]: max(gcTimeUs) ascending
    - [`Max_gcTimeUs_DESC]: max(gcTimeUs) descending
    - [`Max_memoryUsageBytes_ASC]: max(memoryUsageBytes) ascending
    - [`Max_memoryUsageBytes_DESC]: max(memoryUsageBytes) descending
    - [`Max_requestDuration_ASC]: max(requestDuration) ascending
    - [`Max_requestDuration_DESC]: max(requestDuration) descending
    - [`Max_responseBodySize_ASC]: max(responseBodySize) ascending
    - [`Max_responseBodySize_DESC]: max(responseBodySize) descending
    - [`Max_startupCpuTimeUs_ASC]: max(startupCpuTimeUs) ascending
    - [`Max_startupCpuTimeUs_DESC]: max(startupCpuTimeUs) descending
    - [`Max_wallTime_ASC]: max(wallTime) ascending
    - [`Max_wallTime_DESC]: max(wallTime) descending
    - [`Max_wasmMemoryBytes_ASC]: max(wasmMemoryBytes) ascending
    - [`Max_wasmMemoryBytes_DESC]: max(wasmMemoryBytes) descending
    - [`Min_cpuTime_ASC]: min(cpuTime) ascending
    - [`Min_cpuTime_DESC]: min(cpuTime) descending
    - [`Min_duration_ASC]: min(duration) ascending
    - [`Min_duration_DESC]: min(duration) descending
    - [`Min_requestDuration_ASC]: min(requestDuration) ascending
    - [`Min_requestDuration_DESC]: min(requestDuration) descending
    - [`Min_responseBodySize_ASC]: min(responseBodySize) ascending
    - [`Min_responseBodySize_DESC]: min(responseBodySize) descending
    - [`Min_wallTime_ASC]: min(wallTime) ascending
    - [`Min_wallTime_DESC]: min(wallTime) descending
    - [`PreviewConstantScriptId_ASC]: previewConstantScriptId ascending
    - [`PreviewConstantScriptId_DESC]: previewConstantScriptId descending
    - [`PreviewSlug_ASC]: previewSlug ascending
    - [`PreviewSlug_DESC]: previewSlug descending
    - [`Quantiles_cpuTimeP25_ASC]: quantiles(cpuTimeP25) ascending
    - [`Quantiles_cpuTimeP25_DESC]: quantiles(cpuTimeP25) descending
    - [`Quantiles_cpuTimeP50_ASC]: quantiles(cpuTimeP50) ascending
    - [`Quantiles_cpuTimeP50_DESC]: quantiles(cpuTimeP50) descending
    - [`Quantiles_cpuTimeP75_ASC]: quantiles(cpuTimeP75) ascending
    - [`Quantiles_cpuTimeP75_DESC]: quantiles(cpuTimeP75) descending
    - [`Quantiles_cpuTimeP90_ASC]: quantiles(cpuTimeP90) ascending
    - [`Quantiles_cpuTimeP90_DESC]: quantiles(cpuTimeP90) descending
    - [`Quantiles_cpuTimeP95_ASC]: quantiles(cpuTimeP95) ascending
    - [`Quantiles_cpuTimeP95_DESC]: quantiles(cpuTimeP95) descending
    - [`Quantiles_cpuTimeP999_ASC]: quantiles(cpuTimeP999) ascending
    - [`Quantiles_cpuTimeP999_DESC]: quantiles(cpuTimeP999) descending
    - [`Quantiles_cpuTimeP99_ASC]: quantiles(cpuTimeP99) ascending
    - [`Quantiles_cpuTimeP99_DESC]: quantiles(cpuTimeP99) descending
    - [`Quantiles_durationP25_ASC]: quantiles(durationP25) ascending
    - [`Quantiles_durationP25_DESC]: quantiles(durationP25) descending
    - [`Quantiles_durationP50_ASC]: quantiles(durationP50) ascending
    - [`Quantiles_durationP50_DESC]: quantiles(durationP50) descending
    - [`Quantiles_durationP75_ASC]: quantiles(durationP75) ascending
    - [`Quantiles_durationP75_DESC]: quantiles(durationP75) descending
    - [`Quantiles_durationP90_ASC]: quantiles(durationP90) ascending
    - [`Quantiles_durationP90_DESC]: quantiles(durationP90) descending
    - [`Quantiles_durationP95_ASC]: quantiles(durationP95) ascending
    - [`Quantiles_durationP95_DESC]: quantiles(durationP95) descending
    - [`Quantiles_durationP999_ASC]: quantiles(durationP999) ascending
    - [`Quantiles_durationP999_DESC]: quantiles(durationP999) descending
    - [`Quantiles_durationP99_ASC]: quantiles(durationP99) ascending
    - [`Quantiles_durationP99_DESC]: quantiles(durationP99) descending
    - [`Quantiles_gcTimeUsP25_ASC]: quantiles(gcTimeUsP25) ascending
    - [`Quantiles_gcTimeUsP25_DESC]: quantiles(gcTimeUsP25) descending
    - [`Quantiles_gcTimeUsP50_ASC]: quantiles(gcTimeUsP50) ascending
    - [`Quantiles_gcTimeUsP50_DESC]: quantiles(gcTimeUsP50) descending
    - [`Quantiles_gcTimeUsP75_ASC]: quantiles(gcTimeUsP75) ascending
    - [`Quantiles_gcTimeUsP75_DESC]: quantiles(gcTimeUsP75) descending
    - [`Quantiles_gcTimeUsP90_ASC]: quantiles(gcTimeUsP90) ascending
    - [`Quantiles_gcTimeUsP90_DESC]: quantiles(gcTimeUsP90) descending
    - [`Quantiles_gcTimeUsP95_ASC]: quantiles(gcTimeUsP95) ascending
    - [`Quantiles_gcTimeUsP95_DESC]: quantiles(gcTimeUsP95) descending
    - [`Quantiles_gcTimeUsP999_ASC]: quantiles(gcTimeUsP999) ascending
    - [`Quantiles_gcTimeUsP999_DESC]: quantiles(gcTimeUsP999) descending
    - [`Quantiles_gcTimeUsP99_ASC]: quantiles(gcTimeUsP99) ascending
    - [`Quantiles_gcTimeUsP99_DESC]: quantiles(gcTimeUsP99) descending
    - [`Quantiles_memoryUsageBytesP25_ASC]: quantiles(memoryUsageBytesP25)
      ascending
    - [`Quantiles_memoryUsageBytesP25_DESC]: quantiles(memoryUsageBytesP25)
      descending
    - [`Quantiles_memoryUsageBytesP50_ASC]: quantiles(memoryUsageBytesP50)
      ascending
    - [`Quantiles_memoryUsageBytesP50_DESC]: quantiles(memoryUsageBytesP50)
      descending
    - [`Quantiles_memoryUsageBytesP75_ASC]: quantiles(memoryUsageBytesP75)
      ascending
    - [`Quantiles_memoryUsageBytesP75_DESC]: quantiles(memoryUsageBytesP75)
      descending
    - [`Quantiles_memoryUsageBytesP90_ASC]: quantiles(memoryUsageBytesP90)
      ascending
    - [`Quantiles_memoryUsageBytesP90_DESC]: quantiles(memoryUsageBytesP90)
      descending
    - [`Quantiles_memoryUsageBytesP95_ASC]: quantiles(memoryUsageBytesP95)
      ascending
    - [`Quantiles_memoryUsageBytesP95_DESC]: quantiles(memoryUsageBytesP95)
      descending
    - [`Quantiles_memoryUsageBytesP999_ASC]: quantiles(memoryUsageBytesP999)
      ascending
    - [`Quantiles_memoryUsageBytesP999_DESC]: quantiles(memoryUsageBytesP999)
      descending
    - [`Quantiles_memoryUsageBytesP99_ASC]: quantiles(memoryUsageBytesP99)
      ascending
    - [`Quantiles_memoryUsageBytesP99_DESC]: quantiles(memoryUsageBytesP99)
      descending
    - [`Quantiles_requestDurationP25_ASC]: quantiles(requestDurationP25)
      ascending
    - [`Quantiles_requestDurationP25_DESC]: quantiles(requestDurationP25)
      descending
    - [`Quantiles_requestDurationP50_ASC]: quantiles(requestDurationP50)
      ascending
    - [`Quantiles_requestDurationP50_DESC]: quantiles(requestDurationP50)
      descending
    - [`Quantiles_requestDurationP75_ASC]: quantiles(requestDurationP75)
      ascending
    - [`Quantiles_requestDurationP75_DESC]: quantiles(requestDurationP75)
      descending
    - [`Quantiles_requestDurationP90_ASC]: quantiles(requestDurationP90)
      ascending
    - [`Quantiles_requestDurationP90_DESC]: quantiles(requestDurationP90)
      descending
    - [`Quantiles_requestDurationP95_ASC]: quantiles(requestDurationP95)
      ascending
    - [`Quantiles_requestDurationP95_DESC]: quantiles(requestDurationP95)
      descending
    - [`Quantiles_requestDurationP999_ASC]: quantiles(requestDurationP999)
      ascending
    - [`Quantiles_requestDurationP999_DESC]: quantiles(requestDurationP999)
      descending
    - [`Quantiles_requestDurationP99_ASC]: quantiles(requestDurationP99)
      ascending
    - [`Quantiles_requestDurationP99_DESC]: quantiles(requestDurationP99)
      descending
    - [`Quantiles_responseBodySizeP25_ASC]: quantiles(responseBodySizeP25)
      ascending
    - [`Quantiles_responseBodySizeP25_DESC]: quantiles(responseBodySizeP25)
      descending
    - [`Quantiles_responseBodySizeP50_ASC]: quantiles(responseBodySizeP50)
      ascending
    - [`Quantiles_responseBodySizeP50_DESC]: quantiles(responseBodySizeP50)
      descending
    - [`Quantiles_responseBodySizeP75_ASC]: quantiles(responseBodySizeP75)
      ascending
    - [`Quantiles_responseBodySizeP75_DESC]: quantiles(responseBodySizeP75)
      descending
    - [`Quantiles_responseBodySizeP90_ASC]: quantiles(responseBodySizeP90)
      ascending
    - [`Quantiles_responseBodySizeP90_DESC]: quantiles(responseBodySizeP90)
      descending
    - [`Quantiles_responseBodySizeP95_ASC]: quantiles(responseBodySizeP95)
      ascending
    - [`Quantiles_responseBodySizeP95_DESC]: quantiles(responseBodySizeP95)
      descending
    - [`Quantiles_responseBodySizeP999_ASC]: quantiles(responseBodySizeP999)
      ascending
    - [`Quantiles_responseBodySizeP999_DESC]: quantiles(responseBodySizeP999)
      descending
    - [`Quantiles_responseBodySizeP99_ASC]: quantiles(responseBodySizeP99)
      ascending
    - [`Quantiles_responseBodySizeP99_DESC]: quantiles(responseBodySizeP99)
      descending
    - [`Quantiles_startupCpuTimeUsP25_ASC]: quantiles(startupCpuTimeUsP25)
      ascending
    - [`Quantiles_startupCpuTimeUsP25_DESC]: quantiles(startupCpuTimeUsP25)
      descending
    - [`Quantiles_startupCpuTimeUsP50_ASC]: quantiles(startupCpuTimeUsP50)
      ascending
    - [`Quantiles_startupCpuTimeUsP50_DESC]: quantiles(startupCpuTimeUsP50)
      descending
    - [`Quantiles_startupCpuTimeUsP75_ASC]: quantiles(startupCpuTimeUsP75)
      ascending
    - [`Quantiles_startupCpuTimeUsP75_DESC]: quantiles(startupCpuTimeUsP75)
      descending
    - [`Quantiles_startupCpuTimeUsP90_ASC]: quantiles(startupCpuTimeUsP90)
      ascending
    - [`Quantiles_startupCpuTimeUsP90_DESC]: quantiles(startupCpuTimeUsP90)
      descending
    - [`Quantiles_startupCpuTimeUsP95_ASC]: quantiles(startupCpuTimeUsP95)
      ascending
    - [`Quantiles_startupCpuTimeUsP95_DESC]: quantiles(startupCpuTimeUsP95)
      descending
    - [`Quantiles_startupCpuTimeUsP999_ASC]: quantiles(startupCpuTimeUsP999)
      ascending
    - [`Quantiles_startupCpuTimeUsP999_DESC]: quantiles(startupCpuTimeUsP999)
      descending
    - [`Quantiles_startupCpuTimeUsP99_ASC]: quantiles(startupCpuTimeUsP99)
      ascending
    - [`Quantiles_startupCpuTimeUsP99_DESC]: quantiles(startupCpuTimeUsP99)
      descending
    - [`Quantiles_wallTimeP25_ASC]: quantiles(wallTimeP25) ascending
    - [`Quantiles_wallTimeP25_DESC]: quantiles(wallTimeP25) descending
    - [`Quantiles_wallTimeP50_ASC]: quantiles(wallTimeP50) ascending
    - [`Quantiles_wallTimeP50_DESC]: quantiles(wallTimeP50) descending
    - [`Quantiles_wallTimeP75_ASC]: quantiles(wallTimeP75) ascending
    - [`Quantiles_wallTimeP75_DESC]: quantiles(wallTimeP75) descending
    - [`Quantiles_wallTimeP90_ASC]: quantiles(wallTimeP90) ascending
    - [`Quantiles_wallTimeP90_DESC]: quantiles(wallTimeP90) descending
    - [`Quantiles_wallTimeP95_ASC]: quantiles(wallTimeP95) ascending
    - [`Quantiles_wallTimeP95_DESC]: quantiles(wallTimeP95) descending
    - [`Quantiles_wallTimeP999_ASC]: quantiles(wallTimeP999) ascending
    - [`Quantiles_wallTimeP999_DESC]: quantiles(wallTimeP999) descending
    - [`Quantiles_wallTimeP99_ASC]: quantiles(wallTimeP99) ascending
    - [`Quantiles_wallTimeP99_DESC]: quantiles(wallTimeP99) descending
    - [`Quantiles_wasmMemoryBytesP25_ASC]: quantiles(wasmMemoryBytesP25)
      ascending
    - [`Quantiles_wasmMemoryBytesP25_DESC]: quantiles(wasmMemoryBytesP25)
      descending
    - [`Quantiles_wasmMemoryBytesP50_ASC]: quantiles(wasmMemoryBytesP50)
      ascending
    - [`Quantiles_wasmMemoryBytesP50_DESC]: quantiles(wasmMemoryBytesP50)
      descending
    - [`Quantiles_wasmMemoryBytesP75_ASC]: quantiles(wasmMemoryBytesP75)
      ascending
    - [`Quantiles_wasmMemoryBytesP75_DESC]: quantiles(wasmMemoryBytesP75)
      descending
    - [`Quantiles_wasmMemoryBytesP90_ASC]: quantiles(wasmMemoryBytesP90)
      ascending
    - [`Quantiles_wasmMemoryBytesP90_DESC]: quantiles(wasmMemoryBytesP90)
      descending
    - [`Quantiles_wasmMemoryBytesP95_ASC]: quantiles(wasmMemoryBytesP95)
      ascending
    - [`Quantiles_wasmMemoryBytesP95_DESC]: quantiles(wasmMemoryBytesP95)
      descending
    - [`Quantiles_wasmMemoryBytesP999_ASC]: quantiles(wasmMemoryBytesP999)
      ascending
    - [`Quantiles_wasmMemoryBytesP999_DESC]: quantiles(wasmMemoryBytesP999)
      descending
    - [`Quantiles_wasmMemoryBytesP99_ASC]: quantiles(wasmMemoryBytesP99)
      ascending
    - [`Quantiles_wasmMemoryBytesP99_DESC]: quantiles(wasmMemoryBytesP99)
      descending
    - [`ScriptName_ASC]: scriptName ascending
    - [`ScriptName_DESC]: scriptName descending
    - [`ScriptTag_ASC]: scriptTag ascending
    - [`ScriptTag_DESC]: scriptTag descending
    - [`ScriptVersion_ASC]: scriptVersion ascending
    - [`ScriptVersion_DESC]: scriptVersion descending
    - [`StableId_ASC]: stableId ascending
    - [`StableId_DESC]: stableId descending
    - [`Status_ASC]: status ascending
    - [`Status_DESC]: status descending
    - [`Sum_clientDisconnects_ASC]: sum(clientDisconnects) ascending
    - [`Sum_clientDisconnects_DESC]: sum(clientDisconnects) descending
    - [`Sum_cpuTimeUs_ASC]: sum(cpuTimeUs) ascending
    - [`Sum_cpuTimeUs_DESC]: sum(cpuTimeUs) descending
    - [`Sum_duration_ASC]: sum(duration) ascending
    - [`Sum_duration_DESC]: sum(duration) descending
    - [`Sum_errors_ASC]: sum(errors) ascending
    - [`Sum_errors_DESC]: sum(errors) descending
    - [`Sum_fullGcCount_ASC]: sum(fullGcCount) ascending
    - [`Sum_fullGcCount_DESC]: sum(fullGcCount) descending
    - [`Sum_gcTimeUs_ASC]: sum(gcTimeUs) ascending
    - [`Sum_gcTimeUs_DESC]: sum(gcTimeUs) descending
    - [`Sum_requestDuration_ASC]: sum(requestDuration) ascending
    - [`Sum_requestDuration_DESC]: sum(requestDuration) descending
    - [`Sum_requests_ASC]: sum(requests) ascending
    - [`Sum_requests_DESC]: sum(requests) descending
    - [`Sum_responseBodySize_ASC]: sum(responseBodySize) ascending
    - [`Sum_responseBodySize_DESC]: sum(responseBodySize) descending
    - [`Sum_startupCpuTimeUs_ASC]: sum(startupCpuTimeUs) ascending
    - [`Sum_startupCpuTimeUs_DESC]: sum(startupCpuTimeUs) descending
    - [`Sum_subrequests_ASC]: sum(subrequests) ascending
    - [`Sum_subrequests_DESC]: sum(subrequests) descending
    - [`Sum_wallTime_ASC]: sum(wallTime) ascending
    - [`Sum_wallTime_DESC]: sum(wallTime) descending
    - [`UsageModel_ASC]: usageModel ascending
    - [`UsageModel_DESC]: usageModel descending *)

type t = Types.account_workers_invocations_adaptive_order_by

let to_string : t -> string = function
  | `ActorNamespaceId_ASC -> "actorNamespaceId_ASC"
  | `ActorNamespaceId_DESC -> "actorNamespaceId_DESC"
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
  | `CacheStatus_ASC -> "cacheStatus_ASC"
  | `CacheStatus_DESC -> "cacheStatus_DESC"
  | `ColoCode_ASC -> "coloCode_ASC"
  | `ColoCode_DESC -> "coloCode_DESC"
  | `ConstantScriptId_ASC -> "constantScriptId_ASC"
  | `ConstantScriptId_DESC -> "constantScriptId_DESC"
  | `Date_ASC -> "date_ASC"
  | `Date_DESC -> "date_DESC"
  | `DatetimeFifteenMinutes_ASC -> "datetimeFifteenMinutes_ASC"
  | `DatetimeFifteenMinutes_DESC -> "datetimeFifteenMinutes_DESC"
  | `DatetimeFiveMinutes_ASC -> "datetimeFiveMinutes_ASC"
  | `DatetimeFiveMinutes_DESC -> "datetimeFiveMinutes_DESC"
  | `DatetimeHour_ASC -> "datetimeHour_ASC"
  | `DatetimeHour_DESC -> "datetimeHour_DESC"
  | `DatetimeMinute_ASC -> "datetimeMinute_ASC"
  | `DatetimeMinute_DESC -> "datetimeMinute_DESC"
  | `DatetimeSixHours_ASC -> "datetimeSixHours_ASC"
  | `DatetimeSixHours_DESC -> "datetimeSixHours_DESC"
  | `Datetime_ASC -> "datetime_ASC"
  | `Datetime_DESC -> "datetime_DESC"
  | `DispatchNamespaceName_ASC -> "dispatchNamespaceName_ASC"
  | `DispatchNamespaceName_DESC -> "dispatchNamespaceName_DESC"
  | `EnvironmentName_ASC -> "environmentName_ASC"
  | `EnvironmentName_DESC -> "environmentName_DESC"
  | `EventType_ASC -> "eventType_ASC"
  | `EventType_DESC -> "eventType_DESC"
  | `HttpResponseStatus_ASC -> "httpResponseStatus_ASC"
  | `HttpResponseStatus_DESC -> "httpResponseStatus_DESC"
  | `IsDispatcher_ASC -> "isDispatcher_ASC"
  | `IsDispatcher_DESC -> "isDispatcher_DESC"
  | `IsPreview_ASC -> "isPreview_ASC"
  | `IsPreview_DESC -> "isPreview_DESC"
  | `Max_cpuTime_ASC -> "max_cpuTime_ASC"
  | `Max_cpuTime_DESC -> "max_cpuTime_DESC"
  | `Max_duration_ASC -> "max_duration_ASC"
  | `Max_duration_DESC -> "max_duration_DESC"
  | `Max_gcTimeUs_ASC -> "max_gcTimeUs_ASC"
  | `Max_gcTimeUs_DESC -> "max_gcTimeUs_DESC"
  | `Max_memoryUsageBytes_ASC -> "max_memoryUsageBytes_ASC"
  | `Max_memoryUsageBytes_DESC -> "max_memoryUsageBytes_DESC"
  | `Max_requestDuration_ASC -> "max_requestDuration_ASC"
  | `Max_requestDuration_DESC -> "max_requestDuration_DESC"
  | `Max_responseBodySize_ASC -> "max_responseBodySize_ASC"
  | `Max_responseBodySize_DESC -> "max_responseBodySize_DESC"
  | `Max_startupCpuTimeUs_ASC -> "max_startupCpuTimeUs_ASC"
  | `Max_startupCpuTimeUs_DESC -> "max_startupCpuTimeUs_DESC"
  | `Max_wallTime_ASC -> "max_wallTime_ASC"
  | `Max_wallTime_DESC -> "max_wallTime_DESC"
  | `Max_wasmMemoryBytes_ASC -> "max_wasmMemoryBytes_ASC"
  | `Max_wasmMemoryBytes_DESC -> "max_wasmMemoryBytes_DESC"
  | `Min_cpuTime_ASC -> "min_cpuTime_ASC"
  | `Min_cpuTime_DESC -> "min_cpuTime_DESC"
  | `Min_duration_ASC -> "min_duration_ASC"
  | `Min_duration_DESC -> "min_duration_DESC"
  | `Min_requestDuration_ASC -> "min_requestDuration_ASC"
  | `Min_requestDuration_DESC -> "min_requestDuration_DESC"
  | `Min_responseBodySize_ASC -> "min_responseBodySize_ASC"
  | `Min_responseBodySize_DESC -> "min_responseBodySize_DESC"
  | `Min_wallTime_ASC -> "min_wallTime_ASC"
  | `Min_wallTime_DESC -> "min_wallTime_DESC"
  | `PreviewConstantScriptId_ASC -> "previewConstantScriptId_ASC"
  | `PreviewConstantScriptId_DESC -> "previewConstantScriptId_DESC"
  | `PreviewSlug_ASC -> "previewSlug_ASC"
  | `PreviewSlug_DESC -> "previewSlug_DESC"
  | `Quantiles_cpuTimeP25_ASC -> "quantiles_cpuTimeP25_ASC"
  | `Quantiles_cpuTimeP25_DESC -> "quantiles_cpuTimeP25_DESC"
  | `Quantiles_cpuTimeP50_ASC -> "quantiles_cpuTimeP50_ASC"
  | `Quantiles_cpuTimeP50_DESC -> "quantiles_cpuTimeP50_DESC"
  | `Quantiles_cpuTimeP75_ASC -> "quantiles_cpuTimeP75_ASC"
  | `Quantiles_cpuTimeP75_DESC -> "quantiles_cpuTimeP75_DESC"
  | `Quantiles_cpuTimeP90_ASC -> "quantiles_cpuTimeP90_ASC"
  | `Quantiles_cpuTimeP90_DESC -> "quantiles_cpuTimeP90_DESC"
  | `Quantiles_cpuTimeP95_ASC -> "quantiles_cpuTimeP95_ASC"
  | `Quantiles_cpuTimeP95_DESC -> "quantiles_cpuTimeP95_DESC"
  | `Quantiles_cpuTimeP999_ASC -> "quantiles_cpuTimeP999_ASC"
  | `Quantiles_cpuTimeP999_DESC -> "quantiles_cpuTimeP999_DESC"
  | `Quantiles_cpuTimeP99_ASC -> "quantiles_cpuTimeP99_ASC"
  | `Quantiles_cpuTimeP99_DESC -> "quantiles_cpuTimeP99_DESC"
  | `Quantiles_durationP25_ASC -> "quantiles_durationP25_ASC"
  | `Quantiles_durationP25_DESC -> "quantiles_durationP25_DESC"
  | `Quantiles_durationP50_ASC -> "quantiles_durationP50_ASC"
  | `Quantiles_durationP50_DESC -> "quantiles_durationP50_DESC"
  | `Quantiles_durationP75_ASC -> "quantiles_durationP75_ASC"
  | `Quantiles_durationP75_DESC -> "quantiles_durationP75_DESC"
  | `Quantiles_durationP90_ASC -> "quantiles_durationP90_ASC"
  | `Quantiles_durationP90_DESC -> "quantiles_durationP90_DESC"
  | `Quantiles_durationP95_ASC -> "quantiles_durationP95_ASC"
  | `Quantiles_durationP95_DESC -> "quantiles_durationP95_DESC"
  | `Quantiles_durationP999_ASC -> "quantiles_durationP999_ASC"
  | `Quantiles_durationP999_DESC -> "quantiles_durationP999_DESC"
  | `Quantiles_durationP99_ASC -> "quantiles_durationP99_ASC"
  | `Quantiles_durationP99_DESC -> "quantiles_durationP99_DESC"
  | `Quantiles_gcTimeUsP25_ASC -> "quantiles_gcTimeUsP25_ASC"
  | `Quantiles_gcTimeUsP25_DESC -> "quantiles_gcTimeUsP25_DESC"
  | `Quantiles_gcTimeUsP50_ASC -> "quantiles_gcTimeUsP50_ASC"
  | `Quantiles_gcTimeUsP50_DESC -> "quantiles_gcTimeUsP50_DESC"
  | `Quantiles_gcTimeUsP75_ASC -> "quantiles_gcTimeUsP75_ASC"
  | `Quantiles_gcTimeUsP75_DESC -> "quantiles_gcTimeUsP75_DESC"
  | `Quantiles_gcTimeUsP90_ASC -> "quantiles_gcTimeUsP90_ASC"
  | `Quantiles_gcTimeUsP90_DESC -> "quantiles_gcTimeUsP90_DESC"
  | `Quantiles_gcTimeUsP95_ASC -> "quantiles_gcTimeUsP95_ASC"
  | `Quantiles_gcTimeUsP95_DESC -> "quantiles_gcTimeUsP95_DESC"
  | `Quantiles_gcTimeUsP999_ASC -> "quantiles_gcTimeUsP999_ASC"
  | `Quantiles_gcTimeUsP999_DESC -> "quantiles_gcTimeUsP999_DESC"
  | `Quantiles_gcTimeUsP99_ASC -> "quantiles_gcTimeUsP99_ASC"
  | `Quantiles_gcTimeUsP99_DESC -> "quantiles_gcTimeUsP99_DESC"
  | `Quantiles_memoryUsageBytesP25_ASC -> "quantiles_memoryUsageBytesP25_ASC"
  | `Quantiles_memoryUsageBytesP25_DESC -> "quantiles_memoryUsageBytesP25_DESC"
  | `Quantiles_memoryUsageBytesP50_ASC -> "quantiles_memoryUsageBytesP50_ASC"
  | `Quantiles_memoryUsageBytesP50_DESC -> "quantiles_memoryUsageBytesP50_DESC"
  | `Quantiles_memoryUsageBytesP75_ASC -> "quantiles_memoryUsageBytesP75_ASC"
  | `Quantiles_memoryUsageBytesP75_DESC -> "quantiles_memoryUsageBytesP75_DESC"
  | `Quantiles_memoryUsageBytesP90_ASC -> "quantiles_memoryUsageBytesP90_ASC"
  | `Quantiles_memoryUsageBytesP90_DESC -> "quantiles_memoryUsageBytesP90_DESC"
  | `Quantiles_memoryUsageBytesP95_ASC -> "quantiles_memoryUsageBytesP95_ASC"
  | `Quantiles_memoryUsageBytesP95_DESC -> "quantiles_memoryUsageBytesP95_DESC"
  | `Quantiles_memoryUsageBytesP999_ASC -> "quantiles_memoryUsageBytesP999_ASC"
  | `Quantiles_memoryUsageBytesP999_DESC ->
      "quantiles_memoryUsageBytesP999_DESC"
  | `Quantiles_memoryUsageBytesP99_ASC -> "quantiles_memoryUsageBytesP99_ASC"
  | `Quantiles_memoryUsageBytesP99_DESC -> "quantiles_memoryUsageBytesP99_DESC"
  | `Quantiles_requestDurationP25_ASC -> "quantiles_requestDurationP25_ASC"
  | `Quantiles_requestDurationP25_DESC -> "quantiles_requestDurationP25_DESC"
  | `Quantiles_requestDurationP50_ASC -> "quantiles_requestDurationP50_ASC"
  | `Quantiles_requestDurationP50_DESC -> "quantiles_requestDurationP50_DESC"
  | `Quantiles_requestDurationP75_ASC -> "quantiles_requestDurationP75_ASC"
  | `Quantiles_requestDurationP75_DESC -> "quantiles_requestDurationP75_DESC"
  | `Quantiles_requestDurationP90_ASC -> "quantiles_requestDurationP90_ASC"
  | `Quantiles_requestDurationP90_DESC -> "quantiles_requestDurationP90_DESC"
  | `Quantiles_requestDurationP95_ASC -> "quantiles_requestDurationP95_ASC"
  | `Quantiles_requestDurationP95_DESC -> "quantiles_requestDurationP95_DESC"
  | `Quantiles_requestDurationP999_ASC -> "quantiles_requestDurationP999_ASC"
  | `Quantiles_requestDurationP999_DESC -> "quantiles_requestDurationP999_DESC"
  | `Quantiles_requestDurationP99_ASC -> "quantiles_requestDurationP99_ASC"
  | `Quantiles_requestDurationP99_DESC -> "quantiles_requestDurationP99_DESC"
  | `Quantiles_responseBodySizeP25_ASC -> "quantiles_responseBodySizeP25_ASC"
  | `Quantiles_responseBodySizeP25_DESC -> "quantiles_responseBodySizeP25_DESC"
  | `Quantiles_responseBodySizeP50_ASC -> "quantiles_responseBodySizeP50_ASC"
  | `Quantiles_responseBodySizeP50_DESC -> "quantiles_responseBodySizeP50_DESC"
  | `Quantiles_responseBodySizeP75_ASC -> "quantiles_responseBodySizeP75_ASC"
  | `Quantiles_responseBodySizeP75_DESC -> "quantiles_responseBodySizeP75_DESC"
  | `Quantiles_responseBodySizeP90_ASC -> "quantiles_responseBodySizeP90_ASC"
  | `Quantiles_responseBodySizeP90_DESC -> "quantiles_responseBodySizeP90_DESC"
  | `Quantiles_responseBodySizeP95_ASC -> "quantiles_responseBodySizeP95_ASC"
  | `Quantiles_responseBodySizeP95_DESC -> "quantiles_responseBodySizeP95_DESC"
  | `Quantiles_responseBodySizeP999_ASC -> "quantiles_responseBodySizeP999_ASC"
  | `Quantiles_responseBodySizeP999_DESC ->
      "quantiles_responseBodySizeP999_DESC"
  | `Quantiles_responseBodySizeP99_ASC -> "quantiles_responseBodySizeP99_ASC"
  | `Quantiles_responseBodySizeP99_DESC -> "quantiles_responseBodySizeP99_DESC"
  | `Quantiles_startupCpuTimeUsP25_ASC -> "quantiles_startupCpuTimeUsP25_ASC"
  | `Quantiles_startupCpuTimeUsP25_DESC -> "quantiles_startupCpuTimeUsP25_DESC"
  | `Quantiles_startupCpuTimeUsP50_ASC -> "quantiles_startupCpuTimeUsP50_ASC"
  | `Quantiles_startupCpuTimeUsP50_DESC -> "quantiles_startupCpuTimeUsP50_DESC"
  | `Quantiles_startupCpuTimeUsP75_ASC -> "quantiles_startupCpuTimeUsP75_ASC"
  | `Quantiles_startupCpuTimeUsP75_DESC -> "quantiles_startupCpuTimeUsP75_DESC"
  | `Quantiles_startupCpuTimeUsP90_ASC -> "quantiles_startupCpuTimeUsP90_ASC"
  | `Quantiles_startupCpuTimeUsP90_DESC -> "quantiles_startupCpuTimeUsP90_DESC"
  | `Quantiles_startupCpuTimeUsP95_ASC -> "quantiles_startupCpuTimeUsP95_ASC"
  | `Quantiles_startupCpuTimeUsP95_DESC -> "quantiles_startupCpuTimeUsP95_DESC"
  | `Quantiles_startupCpuTimeUsP999_ASC -> "quantiles_startupCpuTimeUsP999_ASC"
  | `Quantiles_startupCpuTimeUsP999_DESC ->
      "quantiles_startupCpuTimeUsP999_DESC"
  | `Quantiles_startupCpuTimeUsP99_ASC -> "quantiles_startupCpuTimeUsP99_ASC"
  | `Quantiles_startupCpuTimeUsP99_DESC -> "quantiles_startupCpuTimeUsP99_DESC"
  | `Quantiles_wallTimeP25_ASC -> "quantiles_wallTimeP25_ASC"
  | `Quantiles_wallTimeP25_DESC -> "quantiles_wallTimeP25_DESC"
  | `Quantiles_wallTimeP50_ASC -> "quantiles_wallTimeP50_ASC"
  | `Quantiles_wallTimeP50_DESC -> "quantiles_wallTimeP50_DESC"
  | `Quantiles_wallTimeP75_ASC -> "quantiles_wallTimeP75_ASC"
  | `Quantiles_wallTimeP75_DESC -> "quantiles_wallTimeP75_DESC"
  | `Quantiles_wallTimeP90_ASC -> "quantiles_wallTimeP90_ASC"
  | `Quantiles_wallTimeP90_DESC -> "quantiles_wallTimeP90_DESC"
  | `Quantiles_wallTimeP95_ASC -> "quantiles_wallTimeP95_ASC"
  | `Quantiles_wallTimeP95_DESC -> "quantiles_wallTimeP95_DESC"
  | `Quantiles_wallTimeP999_ASC -> "quantiles_wallTimeP999_ASC"
  | `Quantiles_wallTimeP999_DESC -> "quantiles_wallTimeP999_DESC"
  | `Quantiles_wallTimeP99_ASC -> "quantiles_wallTimeP99_ASC"
  | `Quantiles_wallTimeP99_DESC -> "quantiles_wallTimeP99_DESC"
  | `Quantiles_wasmMemoryBytesP25_ASC -> "quantiles_wasmMemoryBytesP25_ASC"
  | `Quantiles_wasmMemoryBytesP25_DESC -> "quantiles_wasmMemoryBytesP25_DESC"
  | `Quantiles_wasmMemoryBytesP50_ASC -> "quantiles_wasmMemoryBytesP50_ASC"
  | `Quantiles_wasmMemoryBytesP50_DESC -> "quantiles_wasmMemoryBytesP50_DESC"
  | `Quantiles_wasmMemoryBytesP75_ASC -> "quantiles_wasmMemoryBytesP75_ASC"
  | `Quantiles_wasmMemoryBytesP75_DESC -> "quantiles_wasmMemoryBytesP75_DESC"
  | `Quantiles_wasmMemoryBytesP90_ASC -> "quantiles_wasmMemoryBytesP90_ASC"
  | `Quantiles_wasmMemoryBytesP90_DESC -> "quantiles_wasmMemoryBytesP90_DESC"
  | `Quantiles_wasmMemoryBytesP95_ASC -> "quantiles_wasmMemoryBytesP95_ASC"
  | `Quantiles_wasmMemoryBytesP95_DESC -> "quantiles_wasmMemoryBytesP95_DESC"
  | `Quantiles_wasmMemoryBytesP999_ASC -> "quantiles_wasmMemoryBytesP999_ASC"
  | `Quantiles_wasmMemoryBytesP999_DESC -> "quantiles_wasmMemoryBytesP999_DESC"
  | `Quantiles_wasmMemoryBytesP99_ASC -> "quantiles_wasmMemoryBytesP99_ASC"
  | `Quantiles_wasmMemoryBytesP99_DESC -> "quantiles_wasmMemoryBytesP99_DESC"
  | `ScriptName_ASC -> "scriptName_ASC"
  | `ScriptName_DESC -> "scriptName_DESC"
  | `ScriptTag_ASC -> "scriptTag_ASC"
  | `ScriptTag_DESC -> "scriptTag_DESC"
  | `ScriptVersion_ASC -> "scriptVersion_ASC"
  | `ScriptVersion_DESC -> "scriptVersion_DESC"
  | `StableId_ASC -> "stableId_ASC"
  | `StableId_DESC -> "stableId_DESC"
  | `Status_ASC -> "status_ASC"
  | `Status_DESC -> "status_DESC"
  | `Sum_clientDisconnects_ASC -> "sum_clientDisconnects_ASC"
  | `Sum_clientDisconnects_DESC -> "sum_clientDisconnects_DESC"
  | `Sum_cpuTimeUs_ASC -> "sum_cpuTimeUs_ASC"
  | `Sum_cpuTimeUs_DESC -> "sum_cpuTimeUs_DESC"
  | `Sum_duration_ASC -> "sum_duration_ASC"
  | `Sum_duration_DESC -> "sum_duration_DESC"
  | `Sum_errors_ASC -> "sum_errors_ASC"
  | `Sum_errors_DESC -> "sum_errors_DESC"
  | `Sum_fullGcCount_ASC -> "sum_fullGcCount_ASC"
  | `Sum_fullGcCount_DESC -> "sum_fullGcCount_DESC"
  | `Sum_gcTimeUs_ASC -> "sum_gcTimeUs_ASC"
  | `Sum_gcTimeUs_DESC -> "sum_gcTimeUs_DESC"
  | `Sum_requestDuration_ASC -> "sum_requestDuration_ASC"
  | `Sum_requestDuration_DESC -> "sum_requestDuration_DESC"
  | `Sum_requests_ASC -> "sum_requests_ASC"
  | `Sum_requests_DESC -> "sum_requests_DESC"
  | `Sum_responseBodySize_ASC -> "sum_responseBodySize_ASC"
  | `Sum_responseBodySize_DESC -> "sum_responseBodySize_DESC"
  | `Sum_startupCpuTimeUs_ASC -> "sum_startupCpuTimeUs_ASC"
  | `Sum_startupCpuTimeUs_DESC -> "sum_startupCpuTimeUs_DESC"
  | `Sum_subrequests_ASC -> "sum_subrequests_ASC"
  | `Sum_subrequests_DESC -> "sum_subrequests_DESC"
  | `Sum_wallTime_ASC -> "sum_wallTime_ASC"
  | `Sum_wallTime_DESC -> "sum_wallTime_DESC"
  | `UsageModel_ASC -> "usageModel_ASC"
  | `UsageModel_DESC -> "usageModel_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "actorNamespaceId_ASC" -> `ActorNamespaceId_ASC
  | "actorNamespaceId_DESC" -> `ActorNamespaceId_DESC
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
  | "cacheStatus_ASC" -> `CacheStatus_ASC
  | "cacheStatus_DESC" -> `CacheStatus_DESC
  | "coloCode_ASC" -> `ColoCode_ASC
  | "coloCode_DESC" -> `ColoCode_DESC
  | "constantScriptId_ASC" -> `ConstantScriptId_ASC
  | "constantScriptId_DESC" -> `ConstantScriptId_DESC
  | "date_ASC" -> `Date_ASC
  | "date_DESC" -> `Date_DESC
  | "datetimeFifteenMinutes_ASC" -> `DatetimeFifteenMinutes_ASC
  | "datetimeFifteenMinutes_DESC" -> `DatetimeFifteenMinutes_DESC
  | "datetimeFiveMinutes_ASC" -> `DatetimeFiveMinutes_ASC
  | "datetimeFiveMinutes_DESC" -> `DatetimeFiveMinutes_DESC
  | "datetimeHour_ASC" -> `DatetimeHour_ASC
  | "datetimeHour_DESC" -> `DatetimeHour_DESC
  | "datetimeMinute_ASC" -> `DatetimeMinute_ASC
  | "datetimeMinute_DESC" -> `DatetimeMinute_DESC
  | "datetimeSixHours_ASC" -> `DatetimeSixHours_ASC
  | "datetimeSixHours_DESC" -> `DatetimeSixHours_DESC
  | "datetime_ASC" -> `Datetime_ASC
  | "datetime_DESC" -> `Datetime_DESC
  | "dispatchNamespaceName_ASC" -> `DispatchNamespaceName_ASC
  | "dispatchNamespaceName_DESC" -> `DispatchNamespaceName_DESC
  | "environmentName_ASC" -> `EnvironmentName_ASC
  | "environmentName_DESC" -> `EnvironmentName_DESC
  | "eventType_ASC" -> `EventType_ASC
  | "eventType_DESC" -> `EventType_DESC
  | "httpResponseStatus_ASC" -> `HttpResponseStatus_ASC
  | "httpResponseStatus_DESC" -> `HttpResponseStatus_DESC
  | "isDispatcher_ASC" -> `IsDispatcher_ASC
  | "isDispatcher_DESC" -> `IsDispatcher_DESC
  | "isPreview_ASC" -> `IsPreview_ASC
  | "isPreview_DESC" -> `IsPreview_DESC
  | "max_cpuTime_ASC" -> `Max_cpuTime_ASC
  | "max_cpuTime_DESC" -> `Max_cpuTime_DESC
  | "max_duration_ASC" -> `Max_duration_ASC
  | "max_duration_DESC" -> `Max_duration_DESC
  | "max_gcTimeUs_ASC" -> `Max_gcTimeUs_ASC
  | "max_gcTimeUs_DESC" -> `Max_gcTimeUs_DESC
  | "max_memoryUsageBytes_ASC" -> `Max_memoryUsageBytes_ASC
  | "max_memoryUsageBytes_DESC" -> `Max_memoryUsageBytes_DESC
  | "max_requestDuration_ASC" -> `Max_requestDuration_ASC
  | "max_requestDuration_DESC" -> `Max_requestDuration_DESC
  | "max_responseBodySize_ASC" -> `Max_responseBodySize_ASC
  | "max_responseBodySize_DESC" -> `Max_responseBodySize_DESC
  | "max_startupCpuTimeUs_ASC" -> `Max_startupCpuTimeUs_ASC
  | "max_startupCpuTimeUs_DESC" -> `Max_startupCpuTimeUs_DESC
  | "max_wallTime_ASC" -> `Max_wallTime_ASC
  | "max_wallTime_DESC" -> `Max_wallTime_DESC
  | "max_wasmMemoryBytes_ASC" -> `Max_wasmMemoryBytes_ASC
  | "max_wasmMemoryBytes_DESC" -> `Max_wasmMemoryBytes_DESC
  | "min_cpuTime_ASC" -> `Min_cpuTime_ASC
  | "min_cpuTime_DESC" -> `Min_cpuTime_DESC
  | "min_duration_ASC" -> `Min_duration_ASC
  | "min_duration_DESC" -> `Min_duration_DESC
  | "min_requestDuration_ASC" -> `Min_requestDuration_ASC
  | "min_requestDuration_DESC" -> `Min_requestDuration_DESC
  | "min_responseBodySize_ASC" -> `Min_responseBodySize_ASC
  | "min_responseBodySize_DESC" -> `Min_responseBodySize_DESC
  | "min_wallTime_ASC" -> `Min_wallTime_ASC
  | "min_wallTime_DESC" -> `Min_wallTime_DESC
  | "previewConstantScriptId_ASC" -> `PreviewConstantScriptId_ASC
  | "previewConstantScriptId_DESC" -> `PreviewConstantScriptId_DESC
  | "previewSlug_ASC" -> `PreviewSlug_ASC
  | "previewSlug_DESC" -> `PreviewSlug_DESC
  | "quantiles_cpuTimeP25_ASC" -> `Quantiles_cpuTimeP25_ASC
  | "quantiles_cpuTimeP25_DESC" -> `Quantiles_cpuTimeP25_DESC
  | "quantiles_cpuTimeP50_ASC" -> `Quantiles_cpuTimeP50_ASC
  | "quantiles_cpuTimeP50_DESC" -> `Quantiles_cpuTimeP50_DESC
  | "quantiles_cpuTimeP75_ASC" -> `Quantiles_cpuTimeP75_ASC
  | "quantiles_cpuTimeP75_DESC" -> `Quantiles_cpuTimeP75_DESC
  | "quantiles_cpuTimeP90_ASC" -> `Quantiles_cpuTimeP90_ASC
  | "quantiles_cpuTimeP90_DESC" -> `Quantiles_cpuTimeP90_DESC
  | "quantiles_cpuTimeP95_ASC" -> `Quantiles_cpuTimeP95_ASC
  | "quantiles_cpuTimeP95_DESC" -> `Quantiles_cpuTimeP95_DESC
  | "quantiles_cpuTimeP999_ASC" -> `Quantiles_cpuTimeP999_ASC
  | "quantiles_cpuTimeP999_DESC" -> `Quantiles_cpuTimeP999_DESC
  | "quantiles_cpuTimeP99_ASC" -> `Quantiles_cpuTimeP99_ASC
  | "quantiles_cpuTimeP99_DESC" -> `Quantiles_cpuTimeP99_DESC
  | "quantiles_durationP25_ASC" -> `Quantiles_durationP25_ASC
  | "quantiles_durationP25_DESC" -> `Quantiles_durationP25_DESC
  | "quantiles_durationP50_ASC" -> `Quantiles_durationP50_ASC
  | "quantiles_durationP50_DESC" -> `Quantiles_durationP50_DESC
  | "quantiles_durationP75_ASC" -> `Quantiles_durationP75_ASC
  | "quantiles_durationP75_DESC" -> `Quantiles_durationP75_DESC
  | "quantiles_durationP90_ASC" -> `Quantiles_durationP90_ASC
  | "quantiles_durationP90_DESC" -> `Quantiles_durationP90_DESC
  | "quantiles_durationP95_ASC" -> `Quantiles_durationP95_ASC
  | "quantiles_durationP95_DESC" -> `Quantiles_durationP95_DESC
  | "quantiles_durationP999_ASC" -> `Quantiles_durationP999_ASC
  | "quantiles_durationP999_DESC" -> `Quantiles_durationP999_DESC
  | "quantiles_durationP99_ASC" -> `Quantiles_durationP99_ASC
  | "quantiles_durationP99_DESC" -> `Quantiles_durationP99_DESC
  | "quantiles_gcTimeUsP25_ASC" -> `Quantiles_gcTimeUsP25_ASC
  | "quantiles_gcTimeUsP25_DESC" -> `Quantiles_gcTimeUsP25_DESC
  | "quantiles_gcTimeUsP50_ASC" -> `Quantiles_gcTimeUsP50_ASC
  | "quantiles_gcTimeUsP50_DESC" -> `Quantiles_gcTimeUsP50_DESC
  | "quantiles_gcTimeUsP75_ASC" -> `Quantiles_gcTimeUsP75_ASC
  | "quantiles_gcTimeUsP75_DESC" -> `Quantiles_gcTimeUsP75_DESC
  | "quantiles_gcTimeUsP90_ASC" -> `Quantiles_gcTimeUsP90_ASC
  | "quantiles_gcTimeUsP90_DESC" -> `Quantiles_gcTimeUsP90_DESC
  | "quantiles_gcTimeUsP95_ASC" -> `Quantiles_gcTimeUsP95_ASC
  | "quantiles_gcTimeUsP95_DESC" -> `Quantiles_gcTimeUsP95_DESC
  | "quantiles_gcTimeUsP999_ASC" -> `Quantiles_gcTimeUsP999_ASC
  | "quantiles_gcTimeUsP999_DESC" -> `Quantiles_gcTimeUsP999_DESC
  | "quantiles_gcTimeUsP99_ASC" -> `Quantiles_gcTimeUsP99_ASC
  | "quantiles_gcTimeUsP99_DESC" -> `Quantiles_gcTimeUsP99_DESC
  | "quantiles_memoryUsageBytesP25_ASC" -> `Quantiles_memoryUsageBytesP25_ASC
  | "quantiles_memoryUsageBytesP25_DESC" -> `Quantiles_memoryUsageBytesP25_DESC
  | "quantiles_memoryUsageBytesP50_ASC" -> `Quantiles_memoryUsageBytesP50_ASC
  | "quantiles_memoryUsageBytesP50_DESC" -> `Quantiles_memoryUsageBytesP50_DESC
  | "quantiles_memoryUsageBytesP75_ASC" -> `Quantiles_memoryUsageBytesP75_ASC
  | "quantiles_memoryUsageBytesP75_DESC" -> `Quantiles_memoryUsageBytesP75_DESC
  | "quantiles_memoryUsageBytesP90_ASC" -> `Quantiles_memoryUsageBytesP90_ASC
  | "quantiles_memoryUsageBytesP90_DESC" -> `Quantiles_memoryUsageBytesP90_DESC
  | "quantiles_memoryUsageBytesP95_ASC" -> `Quantiles_memoryUsageBytesP95_ASC
  | "quantiles_memoryUsageBytesP95_DESC" -> `Quantiles_memoryUsageBytesP95_DESC
  | "quantiles_memoryUsageBytesP999_ASC" -> `Quantiles_memoryUsageBytesP999_ASC
  | "quantiles_memoryUsageBytesP999_DESC" ->
      `Quantiles_memoryUsageBytesP999_DESC
  | "quantiles_memoryUsageBytesP99_ASC" -> `Quantiles_memoryUsageBytesP99_ASC
  | "quantiles_memoryUsageBytesP99_DESC" -> `Quantiles_memoryUsageBytesP99_DESC
  | "quantiles_requestDurationP25_ASC" -> `Quantiles_requestDurationP25_ASC
  | "quantiles_requestDurationP25_DESC" -> `Quantiles_requestDurationP25_DESC
  | "quantiles_requestDurationP50_ASC" -> `Quantiles_requestDurationP50_ASC
  | "quantiles_requestDurationP50_DESC" -> `Quantiles_requestDurationP50_DESC
  | "quantiles_requestDurationP75_ASC" -> `Quantiles_requestDurationP75_ASC
  | "quantiles_requestDurationP75_DESC" -> `Quantiles_requestDurationP75_DESC
  | "quantiles_requestDurationP90_ASC" -> `Quantiles_requestDurationP90_ASC
  | "quantiles_requestDurationP90_DESC" -> `Quantiles_requestDurationP90_DESC
  | "quantiles_requestDurationP95_ASC" -> `Quantiles_requestDurationP95_ASC
  | "quantiles_requestDurationP95_DESC" -> `Quantiles_requestDurationP95_DESC
  | "quantiles_requestDurationP999_ASC" -> `Quantiles_requestDurationP999_ASC
  | "quantiles_requestDurationP999_DESC" -> `Quantiles_requestDurationP999_DESC
  | "quantiles_requestDurationP99_ASC" -> `Quantiles_requestDurationP99_ASC
  | "quantiles_requestDurationP99_DESC" -> `Quantiles_requestDurationP99_DESC
  | "quantiles_responseBodySizeP25_ASC" -> `Quantiles_responseBodySizeP25_ASC
  | "quantiles_responseBodySizeP25_DESC" -> `Quantiles_responseBodySizeP25_DESC
  | "quantiles_responseBodySizeP50_ASC" -> `Quantiles_responseBodySizeP50_ASC
  | "quantiles_responseBodySizeP50_DESC" -> `Quantiles_responseBodySizeP50_DESC
  | "quantiles_responseBodySizeP75_ASC" -> `Quantiles_responseBodySizeP75_ASC
  | "quantiles_responseBodySizeP75_DESC" -> `Quantiles_responseBodySizeP75_DESC
  | "quantiles_responseBodySizeP90_ASC" -> `Quantiles_responseBodySizeP90_ASC
  | "quantiles_responseBodySizeP90_DESC" -> `Quantiles_responseBodySizeP90_DESC
  | "quantiles_responseBodySizeP95_ASC" -> `Quantiles_responseBodySizeP95_ASC
  | "quantiles_responseBodySizeP95_DESC" -> `Quantiles_responseBodySizeP95_DESC
  | "quantiles_responseBodySizeP999_ASC" -> `Quantiles_responseBodySizeP999_ASC
  | "quantiles_responseBodySizeP999_DESC" ->
      `Quantiles_responseBodySizeP999_DESC
  | "quantiles_responseBodySizeP99_ASC" -> `Quantiles_responseBodySizeP99_ASC
  | "quantiles_responseBodySizeP99_DESC" -> `Quantiles_responseBodySizeP99_DESC
  | "quantiles_startupCpuTimeUsP25_ASC" -> `Quantiles_startupCpuTimeUsP25_ASC
  | "quantiles_startupCpuTimeUsP25_DESC" -> `Quantiles_startupCpuTimeUsP25_DESC
  | "quantiles_startupCpuTimeUsP50_ASC" -> `Quantiles_startupCpuTimeUsP50_ASC
  | "quantiles_startupCpuTimeUsP50_DESC" -> `Quantiles_startupCpuTimeUsP50_DESC
  | "quantiles_startupCpuTimeUsP75_ASC" -> `Quantiles_startupCpuTimeUsP75_ASC
  | "quantiles_startupCpuTimeUsP75_DESC" -> `Quantiles_startupCpuTimeUsP75_DESC
  | "quantiles_startupCpuTimeUsP90_ASC" -> `Quantiles_startupCpuTimeUsP90_ASC
  | "quantiles_startupCpuTimeUsP90_DESC" -> `Quantiles_startupCpuTimeUsP90_DESC
  | "quantiles_startupCpuTimeUsP95_ASC" -> `Quantiles_startupCpuTimeUsP95_ASC
  | "quantiles_startupCpuTimeUsP95_DESC" -> `Quantiles_startupCpuTimeUsP95_DESC
  | "quantiles_startupCpuTimeUsP999_ASC" -> `Quantiles_startupCpuTimeUsP999_ASC
  | "quantiles_startupCpuTimeUsP999_DESC" ->
      `Quantiles_startupCpuTimeUsP999_DESC
  | "quantiles_startupCpuTimeUsP99_ASC" -> `Quantiles_startupCpuTimeUsP99_ASC
  | "quantiles_startupCpuTimeUsP99_DESC" -> `Quantiles_startupCpuTimeUsP99_DESC
  | "quantiles_wallTimeP25_ASC" -> `Quantiles_wallTimeP25_ASC
  | "quantiles_wallTimeP25_DESC" -> `Quantiles_wallTimeP25_DESC
  | "quantiles_wallTimeP50_ASC" -> `Quantiles_wallTimeP50_ASC
  | "quantiles_wallTimeP50_DESC" -> `Quantiles_wallTimeP50_DESC
  | "quantiles_wallTimeP75_ASC" -> `Quantiles_wallTimeP75_ASC
  | "quantiles_wallTimeP75_DESC" -> `Quantiles_wallTimeP75_DESC
  | "quantiles_wallTimeP90_ASC" -> `Quantiles_wallTimeP90_ASC
  | "quantiles_wallTimeP90_DESC" -> `Quantiles_wallTimeP90_DESC
  | "quantiles_wallTimeP95_ASC" -> `Quantiles_wallTimeP95_ASC
  | "quantiles_wallTimeP95_DESC" -> `Quantiles_wallTimeP95_DESC
  | "quantiles_wallTimeP999_ASC" -> `Quantiles_wallTimeP999_ASC
  | "quantiles_wallTimeP999_DESC" -> `Quantiles_wallTimeP999_DESC
  | "quantiles_wallTimeP99_ASC" -> `Quantiles_wallTimeP99_ASC
  | "quantiles_wallTimeP99_DESC" -> `Quantiles_wallTimeP99_DESC
  | "quantiles_wasmMemoryBytesP25_ASC" -> `Quantiles_wasmMemoryBytesP25_ASC
  | "quantiles_wasmMemoryBytesP25_DESC" -> `Quantiles_wasmMemoryBytesP25_DESC
  | "quantiles_wasmMemoryBytesP50_ASC" -> `Quantiles_wasmMemoryBytesP50_ASC
  | "quantiles_wasmMemoryBytesP50_DESC" -> `Quantiles_wasmMemoryBytesP50_DESC
  | "quantiles_wasmMemoryBytesP75_ASC" -> `Quantiles_wasmMemoryBytesP75_ASC
  | "quantiles_wasmMemoryBytesP75_DESC" -> `Quantiles_wasmMemoryBytesP75_DESC
  | "quantiles_wasmMemoryBytesP90_ASC" -> `Quantiles_wasmMemoryBytesP90_ASC
  | "quantiles_wasmMemoryBytesP90_DESC" -> `Quantiles_wasmMemoryBytesP90_DESC
  | "quantiles_wasmMemoryBytesP95_ASC" -> `Quantiles_wasmMemoryBytesP95_ASC
  | "quantiles_wasmMemoryBytesP95_DESC" -> `Quantiles_wasmMemoryBytesP95_DESC
  | "quantiles_wasmMemoryBytesP999_ASC" -> `Quantiles_wasmMemoryBytesP999_ASC
  | "quantiles_wasmMemoryBytesP999_DESC" -> `Quantiles_wasmMemoryBytesP999_DESC
  | "quantiles_wasmMemoryBytesP99_ASC" -> `Quantiles_wasmMemoryBytesP99_ASC
  | "quantiles_wasmMemoryBytesP99_DESC" -> `Quantiles_wasmMemoryBytesP99_DESC
  | "scriptName_ASC" -> `ScriptName_ASC
  | "scriptName_DESC" -> `ScriptName_DESC
  | "scriptTag_ASC" -> `ScriptTag_ASC
  | "scriptTag_DESC" -> `ScriptTag_DESC
  | "scriptVersion_ASC" -> `ScriptVersion_ASC
  | "scriptVersion_DESC" -> `ScriptVersion_DESC
  | "stableId_ASC" -> `StableId_ASC
  | "stableId_DESC" -> `StableId_DESC
  | "status_ASC" -> `Status_ASC
  | "status_DESC" -> `Status_DESC
  | "sum_clientDisconnects_ASC" -> `Sum_clientDisconnects_ASC
  | "sum_clientDisconnects_DESC" -> `Sum_clientDisconnects_DESC
  | "sum_cpuTimeUs_ASC" -> `Sum_cpuTimeUs_ASC
  | "sum_cpuTimeUs_DESC" -> `Sum_cpuTimeUs_DESC
  | "sum_duration_ASC" -> `Sum_duration_ASC
  | "sum_duration_DESC" -> `Sum_duration_DESC
  | "sum_errors_ASC" -> `Sum_errors_ASC
  | "sum_errors_DESC" -> `Sum_errors_DESC
  | "sum_fullGcCount_ASC" -> `Sum_fullGcCount_ASC
  | "sum_fullGcCount_DESC" -> `Sum_fullGcCount_DESC
  | "sum_gcTimeUs_ASC" -> `Sum_gcTimeUs_ASC
  | "sum_gcTimeUs_DESC" -> `Sum_gcTimeUs_DESC
  | "sum_requestDuration_ASC" -> `Sum_requestDuration_ASC
  | "sum_requestDuration_DESC" -> `Sum_requestDuration_DESC
  | "sum_requests_ASC" -> `Sum_requests_ASC
  | "sum_requests_DESC" -> `Sum_requests_DESC
  | "sum_responseBodySize_ASC" -> `Sum_responseBodySize_ASC
  | "sum_responseBodySize_DESC" -> `Sum_responseBodySize_DESC
  | "sum_startupCpuTimeUs_ASC" -> `Sum_startupCpuTimeUs_ASC
  | "sum_startupCpuTimeUs_DESC" -> `Sum_startupCpuTimeUs_DESC
  | "sum_subrequests_ASC" -> `Sum_subrequests_ASC
  | "sum_subrequests_DESC" -> `Sum_subrequests_DESC
  | "sum_wallTime_ASC" -> `Sum_wallTime_ASC
  | "sum_wallTime_DESC" -> `Sum_wallTime_DESC
  | "usageModel_ASC" -> `UsageModel_ASC
  | "usageModel_DESC" -> `UsageModel_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountWorkersInvocationsAdaptiveOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
