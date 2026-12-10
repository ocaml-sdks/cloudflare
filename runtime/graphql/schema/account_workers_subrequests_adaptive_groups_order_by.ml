(** The enum [AccountWorkersSubrequestsAdaptiveGroupsOrderBy].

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
    - [`EnvironmentName_ASC]: environmentName ascending
    - [`EnvironmentName_DESC]: environmentName descending
    - [`Hostname_ASC]: hostname ascending
    - [`Hostname_DESC]: hostname descending
    - [`HttpResponseStatus_ASC]: httpResponseStatus ascending
    - [`HttpResponseStatus_DESC]: httpResponseStatus descending
    - [`IsPreview_ASC]: isPreview ascending
    - [`IsPreview_DESC]: isPreview descending
    - [`PreviewConstantScriptId_ASC]: previewConstantScriptId ascending
    - [`PreviewConstantScriptId_DESC]: previewConstantScriptId descending
    - [`PreviewSlug_ASC]: previewSlug ascending
    - [`PreviewSlug_DESC]: previewSlug descending
    - [`Quantiles_timeToResponseDrainedUsP25_ASC]:
      quantiles(timeToResponseDrainedUsP25) ascending
    - [`Quantiles_timeToResponseDrainedUsP25_DESC]:
      quantiles(timeToResponseDrainedUsP25) descending
    - [`Quantiles_timeToResponseDrainedUsP50_ASC]:
      quantiles(timeToResponseDrainedUsP50) ascending
    - [`Quantiles_timeToResponseDrainedUsP50_DESC]:
      quantiles(timeToResponseDrainedUsP50) descending
    - [`Quantiles_timeToResponseDrainedUsP75_ASC]:
      quantiles(timeToResponseDrainedUsP75) ascending
    - [`Quantiles_timeToResponseDrainedUsP75_DESC]:
      quantiles(timeToResponseDrainedUsP75) descending
    - [`Quantiles_timeToResponseDrainedUsP90_ASC]:
      quantiles(timeToResponseDrainedUsP90) ascending
    - [`Quantiles_timeToResponseDrainedUsP90_DESC]:
      quantiles(timeToResponseDrainedUsP90) descending
    - [`Quantiles_timeToResponseDrainedUsP95_ASC]:
      quantiles(timeToResponseDrainedUsP95) ascending
    - [`Quantiles_timeToResponseDrainedUsP95_DESC]:
      quantiles(timeToResponseDrainedUsP95) descending
    - [`Quantiles_timeToResponseDrainedUsP999_ASC]:
      quantiles(timeToResponseDrainedUsP999) ascending
    - [`Quantiles_timeToResponseDrainedUsP999_DESC]:
      quantiles(timeToResponseDrainedUsP999) descending
    - [`Quantiles_timeToResponseDrainedUsP99_ASC]:
      quantiles(timeToResponseDrainedUsP99) ascending
    - [`Quantiles_timeToResponseDrainedUsP99_DESC]:
      quantiles(timeToResponseDrainedUsP99) descending
    - [`Quantiles_timeToResponseUsP25_ASC]: quantiles(timeToResponseUsP25)
      ascending
    - [`Quantiles_timeToResponseUsP25_DESC]: quantiles(timeToResponseUsP25)
      descending
    - [`Quantiles_timeToResponseUsP50_ASC]: quantiles(timeToResponseUsP50)
      ascending
    - [`Quantiles_timeToResponseUsP50_DESC]: quantiles(timeToResponseUsP50)
      descending
    - [`Quantiles_timeToResponseUsP75_ASC]: quantiles(timeToResponseUsP75)
      ascending
    - [`Quantiles_timeToResponseUsP75_DESC]: quantiles(timeToResponseUsP75)
      descending
    - [`Quantiles_timeToResponseUsP90_ASC]: quantiles(timeToResponseUsP90)
      ascending
    - [`Quantiles_timeToResponseUsP90_DESC]: quantiles(timeToResponseUsP90)
      descending
    - [`Quantiles_timeToResponseUsP95_ASC]: quantiles(timeToResponseUsP95)
      ascending
    - [`Quantiles_timeToResponseUsP95_DESC]: quantiles(timeToResponseUsP95)
      descending
    - [`Quantiles_timeToResponseUsP999_ASC]: quantiles(timeToResponseUsP999)
      ascending
    - [`Quantiles_timeToResponseUsP999_DESC]: quantiles(timeToResponseUsP999)
      descending
    - [`Quantiles_timeToResponseUsP99_ASC]: quantiles(timeToResponseUsP99)
      ascending
    - [`Quantiles_timeToResponseUsP99_DESC]: quantiles(timeToResponseUsP99)
      descending
    - [`RequestOutcome_ASC]: requestOutcome ascending
    - [`RequestOutcome_DESC]: requestOutcome descending
    - [`ScriptName_ASC]: scriptName ascending
    - [`ScriptName_DESC]: scriptName descending
    - [`ScriptTag_ASC]: scriptTag ascending
    - [`ScriptTag_DESC]: scriptTag descending
    - [`ScriptVersion_ASC]: scriptVersion ascending
    - [`ScriptVersion_DESC]: scriptVersion descending
    - [`StableId_ASC]: stableId ascending
    - [`StableId_DESC]: stableId descending
    - [`Sum_requestBodySizeUncached_ASC]: sum(requestBodySizeUncached) ascending
    - [`Sum_requestBodySizeUncached_DESC]: sum(requestBodySizeUncached)
      descending
    - [`Sum_requestBodySize_ASC]: sum(requestBodySize) ascending
    - [`Sum_requestBodySize_DESC]: sum(requestBodySize) descending
    - [`Sum_responseBodySize_ASC]: sum(responseBodySize) ascending
    - [`Sum_responseBodySize_DESC]: sum(responseBodySize) descending
    - [`Sum_subrequests_ASC]: sum(subrequests) ascending
    - [`Sum_subrequests_DESC]: sum(subrequests) descending
    - [`Sum_timeToResponseDrainedUs_ASC]: sum(timeToResponseDrainedUs) ascending
    - [`Sum_timeToResponseDrainedUs_DESC]: sum(timeToResponseDrainedUs)
      descending
    - [`Sum_timeToResponseUs_ASC]: sum(timeToResponseUs) ascending
    - [`Sum_timeToResponseUs_DESC]: sum(timeToResponseUs) descending
    - [`UsageModel_ASC]: usageModel ascending
    - [`UsageModel_DESC]: usageModel descending *)

type t = Types.account_workers_subrequests_adaptive_groups_order_by

let to_string : t -> string = function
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
  | `EnvironmentName_ASC -> "environmentName_ASC"
  | `EnvironmentName_DESC -> "environmentName_DESC"
  | `Hostname_ASC -> "hostname_ASC"
  | `Hostname_DESC -> "hostname_DESC"
  | `HttpResponseStatus_ASC -> "httpResponseStatus_ASC"
  | `HttpResponseStatus_DESC -> "httpResponseStatus_DESC"
  | `IsPreview_ASC -> "isPreview_ASC"
  | `IsPreview_DESC -> "isPreview_DESC"
  | `PreviewConstantScriptId_ASC -> "previewConstantScriptId_ASC"
  | `PreviewConstantScriptId_DESC -> "previewConstantScriptId_DESC"
  | `PreviewSlug_ASC -> "previewSlug_ASC"
  | `PreviewSlug_DESC -> "previewSlug_DESC"
  | `Quantiles_timeToResponseDrainedUsP25_ASC ->
      "quantiles_timeToResponseDrainedUsP25_ASC"
  | `Quantiles_timeToResponseDrainedUsP25_DESC ->
      "quantiles_timeToResponseDrainedUsP25_DESC"
  | `Quantiles_timeToResponseDrainedUsP50_ASC ->
      "quantiles_timeToResponseDrainedUsP50_ASC"
  | `Quantiles_timeToResponseDrainedUsP50_DESC ->
      "quantiles_timeToResponseDrainedUsP50_DESC"
  | `Quantiles_timeToResponseDrainedUsP75_ASC ->
      "quantiles_timeToResponseDrainedUsP75_ASC"
  | `Quantiles_timeToResponseDrainedUsP75_DESC ->
      "quantiles_timeToResponseDrainedUsP75_DESC"
  | `Quantiles_timeToResponseDrainedUsP90_ASC ->
      "quantiles_timeToResponseDrainedUsP90_ASC"
  | `Quantiles_timeToResponseDrainedUsP90_DESC ->
      "quantiles_timeToResponseDrainedUsP90_DESC"
  | `Quantiles_timeToResponseDrainedUsP95_ASC ->
      "quantiles_timeToResponseDrainedUsP95_ASC"
  | `Quantiles_timeToResponseDrainedUsP95_DESC ->
      "quantiles_timeToResponseDrainedUsP95_DESC"
  | `Quantiles_timeToResponseDrainedUsP999_ASC ->
      "quantiles_timeToResponseDrainedUsP999_ASC"
  | `Quantiles_timeToResponseDrainedUsP999_DESC ->
      "quantiles_timeToResponseDrainedUsP999_DESC"
  | `Quantiles_timeToResponseDrainedUsP99_ASC ->
      "quantiles_timeToResponseDrainedUsP99_ASC"
  | `Quantiles_timeToResponseDrainedUsP99_DESC ->
      "quantiles_timeToResponseDrainedUsP99_DESC"
  | `Quantiles_timeToResponseUsP25_ASC -> "quantiles_timeToResponseUsP25_ASC"
  | `Quantiles_timeToResponseUsP25_DESC -> "quantiles_timeToResponseUsP25_DESC"
  | `Quantiles_timeToResponseUsP50_ASC -> "quantiles_timeToResponseUsP50_ASC"
  | `Quantiles_timeToResponseUsP50_DESC -> "quantiles_timeToResponseUsP50_DESC"
  | `Quantiles_timeToResponseUsP75_ASC -> "quantiles_timeToResponseUsP75_ASC"
  | `Quantiles_timeToResponseUsP75_DESC -> "quantiles_timeToResponseUsP75_DESC"
  | `Quantiles_timeToResponseUsP90_ASC -> "quantiles_timeToResponseUsP90_ASC"
  | `Quantiles_timeToResponseUsP90_DESC -> "quantiles_timeToResponseUsP90_DESC"
  | `Quantiles_timeToResponseUsP95_ASC -> "quantiles_timeToResponseUsP95_ASC"
  | `Quantiles_timeToResponseUsP95_DESC -> "quantiles_timeToResponseUsP95_DESC"
  | `Quantiles_timeToResponseUsP999_ASC -> "quantiles_timeToResponseUsP999_ASC"
  | `Quantiles_timeToResponseUsP999_DESC ->
      "quantiles_timeToResponseUsP999_DESC"
  | `Quantiles_timeToResponseUsP99_ASC -> "quantiles_timeToResponseUsP99_ASC"
  | `Quantiles_timeToResponseUsP99_DESC -> "quantiles_timeToResponseUsP99_DESC"
  | `RequestOutcome_ASC -> "requestOutcome_ASC"
  | `RequestOutcome_DESC -> "requestOutcome_DESC"
  | `ScriptName_ASC -> "scriptName_ASC"
  | `ScriptName_DESC -> "scriptName_DESC"
  | `ScriptTag_ASC -> "scriptTag_ASC"
  | `ScriptTag_DESC -> "scriptTag_DESC"
  | `ScriptVersion_ASC -> "scriptVersion_ASC"
  | `ScriptVersion_DESC -> "scriptVersion_DESC"
  | `StableId_ASC -> "stableId_ASC"
  | `StableId_DESC -> "stableId_DESC"
  | `Sum_requestBodySizeUncached_ASC -> "sum_requestBodySizeUncached_ASC"
  | `Sum_requestBodySizeUncached_DESC -> "sum_requestBodySizeUncached_DESC"
  | `Sum_requestBodySize_ASC -> "sum_requestBodySize_ASC"
  | `Sum_requestBodySize_DESC -> "sum_requestBodySize_DESC"
  | `Sum_responseBodySize_ASC -> "sum_responseBodySize_ASC"
  | `Sum_responseBodySize_DESC -> "sum_responseBodySize_DESC"
  | `Sum_subrequests_ASC -> "sum_subrequests_ASC"
  | `Sum_subrequests_DESC -> "sum_subrequests_DESC"
  | `Sum_timeToResponseDrainedUs_ASC -> "sum_timeToResponseDrainedUs_ASC"
  | `Sum_timeToResponseDrainedUs_DESC -> "sum_timeToResponseDrainedUs_DESC"
  | `Sum_timeToResponseUs_ASC -> "sum_timeToResponseUs_ASC"
  | `Sum_timeToResponseUs_DESC -> "sum_timeToResponseUs_DESC"
  | `UsageModel_ASC -> "usageModel_ASC"
  | `UsageModel_DESC -> "usageModel_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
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
  | "environmentName_ASC" -> `EnvironmentName_ASC
  | "environmentName_DESC" -> `EnvironmentName_DESC
  | "hostname_ASC" -> `Hostname_ASC
  | "hostname_DESC" -> `Hostname_DESC
  | "httpResponseStatus_ASC" -> `HttpResponseStatus_ASC
  | "httpResponseStatus_DESC" -> `HttpResponseStatus_DESC
  | "isPreview_ASC" -> `IsPreview_ASC
  | "isPreview_DESC" -> `IsPreview_DESC
  | "previewConstantScriptId_ASC" -> `PreviewConstantScriptId_ASC
  | "previewConstantScriptId_DESC" -> `PreviewConstantScriptId_DESC
  | "previewSlug_ASC" -> `PreviewSlug_ASC
  | "previewSlug_DESC" -> `PreviewSlug_DESC
  | "quantiles_timeToResponseDrainedUsP25_ASC" ->
      `Quantiles_timeToResponseDrainedUsP25_ASC
  | "quantiles_timeToResponseDrainedUsP25_DESC" ->
      `Quantiles_timeToResponseDrainedUsP25_DESC
  | "quantiles_timeToResponseDrainedUsP50_ASC" ->
      `Quantiles_timeToResponseDrainedUsP50_ASC
  | "quantiles_timeToResponseDrainedUsP50_DESC" ->
      `Quantiles_timeToResponseDrainedUsP50_DESC
  | "quantiles_timeToResponseDrainedUsP75_ASC" ->
      `Quantiles_timeToResponseDrainedUsP75_ASC
  | "quantiles_timeToResponseDrainedUsP75_DESC" ->
      `Quantiles_timeToResponseDrainedUsP75_DESC
  | "quantiles_timeToResponseDrainedUsP90_ASC" ->
      `Quantiles_timeToResponseDrainedUsP90_ASC
  | "quantiles_timeToResponseDrainedUsP90_DESC" ->
      `Quantiles_timeToResponseDrainedUsP90_DESC
  | "quantiles_timeToResponseDrainedUsP95_ASC" ->
      `Quantiles_timeToResponseDrainedUsP95_ASC
  | "quantiles_timeToResponseDrainedUsP95_DESC" ->
      `Quantiles_timeToResponseDrainedUsP95_DESC
  | "quantiles_timeToResponseDrainedUsP999_ASC" ->
      `Quantiles_timeToResponseDrainedUsP999_ASC
  | "quantiles_timeToResponseDrainedUsP999_DESC" ->
      `Quantiles_timeToResponseDrainedUsP999_DESC
  | "quantiles_timeToResponseDrainedUsP99_ASC" ->
      `Quantiles_timeToResponseDrainedUsP99_ASC
  | "quantiles_timeToResponseDrainedUsP99_DESC" ->
      `Quantiles_timeToResponseDrainedUsP99_DESC
  | "quantiles_timeToResponseUsP25_ASC" -> `Quantiles_timeToResponseUsP25_ASC
  | "quantiles_timeToResponseUsP25_DESC" -> `Quantiles_timeToResponseUsP25_DESC
  | "quantiles_timeToResponseUsP50_ASC" -> `Quantiles_timeToResponseUsP50_ASC
  | "quantiles_timeToResponseUsP50_DESC" -> `Quantiles_timeToResponseUsP50_DESC
  | "quantiles_timeToResponseUsP75_ASC" -> `Quantiles_timeToResponseUsP75_ASC
  | "quantiles_timeToResponseUsP75_DESC" -> `Quantiles_timeToResponseUsP75_DESC
  | "quantiles_timeToResponseUsP90_ASC" -> `Quantiles_timeToResponseUsP90_ASC
  | "quantiles_timeToResponseUsP90_DESC" -> `Quantiles_timeToResponseUsP90_DESC
  | "quantiles_timeToResponseUsP95_ASC" -> `Quantiles_timeToResponseUsP95_ASC
  | "quantiles_timeToResponseUsP95_DESC" -> `Quantiles_timeToResponseUsP95_DESC
  | "quantiles_timeToResponseUsP999_ASC" -> `Quantiles_timeToResponseUsP999_ASC
  | "quantiles_timeToResponseUsP999_DESC" ->
      `Quantiles_timeToResponseUsP999_DESC
  | "quantiles_timeToResponseUsP99_ASC" -> `Quantiles_timeToResponseUsP99_ASC
  | "quantiles_timeToResponseUsP99_DESC" -> `Quantiles_timeToResponseUsP99_DESC
  | "requestOutcome_ASC" -> `RequestOutcome_ASC
  | "requestOutcome_DESC" -> `RequestOutcome_DESC
  | "scriptName_ASC" -> `ScriptName_ASC
  | "scriptName_DESC" -> `ScriptName_DESC
  | "scriptTag_ASC" -> `ScriptTag_ASC
  | "scriptTag_DESC" -> `ScriptTag_DESC
  | "scriptVersion_ASC" -> `ScriptVersion_ASC
  | "scriptVersion_DESC" -> `ScriptVersion_DESC
  | "stableId_ASC" -> `StableId_ASC
  | "stableId_DESC" -> `StableId_DESC
  | "sum_requestBodySizeUncached_ASC" -> `Sum_requestBodySizeUncached_ASC
  | "sum_requestBodySizeUncached_DESC" -> `Sum_requestBodySizeUncached_DESC
  | "sum_requestBodySize_ASC" -> `Sum_requestBodySize_ASC
  | "sum_requestBodySize_DESC" -> `Sum_requestBodySize_DESC
  | "sum_responseBodySize_ASC" -> `Sum_responseBodySize_ASC
  | "sum_responseBodySize_DESC" -> `Sum_responseBodySize_DESC
  | "sum_subrequests_ASC" -> `Sum_subrequests_ASC
  | "sum_subrequests_DESC" -> `Sum_subrequests_DESC
  | "sum_timeToResponseDrainedUs_ASC" -> `Sum_timeToResponseDrainedUs_ASC
  | "sum_timeToResponseDrainedUs_DESC" -> `Sum_timeToResponseDrainedUs_DESC
  | "sum_timeToResponseUs_ASC" -> `Sum_timeToResponseUs_ASC
  | "sum_timeToResponseUs_DESC" -> `Sum_timeToResponseUs_DESC
  | "usageModel_ASC" -> `UsageModel_ASC
  | "usageModel_DESC" -> `UsageModel_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountWorkersSubrequestsAdaptiveGroupsOrderBy"
         ~dec:of_string ~enc:to_string Jsont.string))
