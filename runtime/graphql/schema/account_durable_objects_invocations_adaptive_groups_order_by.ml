(** The enum [AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy].

    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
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
    - [`IsPreview_ASC]: isPreview ascending
    - [`IsPreview_DESC]: isPreview descending
    - [`Max_datetime_ASC]: max(datetime) ascending
    - [`Max_datetime_DESC]: max(datetime) descending
    - [`Max_responseBodySize_ASC]: max(responseBodySize) ascending
    - [`Max_responseBodySize_DESC]: max(responseBodySize) descending
    - [`Max_wallTime_ASC]: max(wallTime) ascending
    - [`Max_wallTime_DESC]: max(wallTime) descending
    - [`Min_responseBodySize_ASC]: min(responseBodySize) ascending
    - [`Min_responseBodySize_DESC]: min(responseBodySize) descending
    - [`Min_wallTime_ASC]: min(wallTime) ascending
    - [`Min_wallTime_DESC]: min(wallTime) descending
    - [`Name_ASC]: name ascending
    - [`Name_DESC]: name descending
    - [`NamespaceId_ASC]: namespaceId ascending
    - [`NamespaceId_DESC]: namespaceId descending
    - [`ObjectId_ASC]: objectId ascending
    - [`ObjectId_DESC]: objectId descending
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
    - [`ScriptName_ASC]: scriptName ascending
    - [`ScriptName_DESC]: scriptName descending
    - [`ScriptVersion_ASC]: scriptVersion ascending
    - [`ScriptVersion_DESC]: scriptVersion descending
    - [`StableId_ASC]: stableId ascending
    - [`StableId_DESC]: stableId descending
    - [`Status_ASC]: status ascending
    - [`Status_DESC]: status descending
    - [`Sum_errors_ASC]: sum(errors) ascending
    - [`Sum_errors_DESC]: sum(errors) descending
    - [`Sum_requests_ASC]: sum(requests) ascending
    - [`Sum_requests_DESC]: sum(requests) descending
    - [`Sum_responseBodySize_ASC]: sum(responseBodySize) ascending
    - [`Sum_responseBodySize_DESC]: sum(responseBodySize) descending
    - [`Sum_wallTime_ASC]: sum(wallTime) ascending
    - [`Sum_wallTime_DESC]: sum(wallTime) descending
    - [`Type_ASC]: type ascending
    - [`Type_DESC]: type descending *)

type t = Types.account_durable_objects_invocations_adaptive_groups_order_by

let to_string : t -> string = function
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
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
  | `IsPreview_ASC -> "isPreview_ASC"
  | `IsPreview_DESC -> "isPreview_DESC"
  | `Max_datetime_ASC -> "max_datetime_ASC"
  | `Max_datetime_DESC -> "max_datetime_DESC"
  | `Max_responseBodySize_ASC -> "max_responseBodySize_ASC"
  | `Max_responseBodySize_DESC -> "max_responseBodySize_DESC"
  | `Max_wallTime_ASC -> "max_wallTime_ASC"
  | `Max_wallTime_DESC -> "max_wallTime_DESC"
  | `Min_responseBodySize_ASC -> "min_responseBodySize_ASC"
  | `Min_responseBodySize_DESC -> "min_responseBodySize_DESC"
  | `Min_wallTime_ASC -> "min_wallTime_ASC"
  | `Min_wallTime_DESC -> "min_wallTime_DESC"
  | `Name_ASC -> "name_ASC"
  | `Name_DESC -> "name_DESC"
  | `NamespaceId_ASC -> "namespaceId_ASC"
  | `NamespaceId_DESC -> "namespaceId_DESC"
  | `ObjectId_ASC -> "objectId_ASC"
  | `ObjectId_DESC -> "objectId_DESC"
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
  | `ScriptName_ASC -> "scriptName_ASC"
  | `ScriptName_DESC -> "scriptName_DESC"
  | `ScriptVersion_ASC -> "scriptVersion_ASC"
  | `ScriptVersion_DESC -> "scriptVersion_DESC"
  | `StableId_ASC -> "stableId_ASC"
  | `StableId_DESC -> "stableId_DESC"
  | `Status_ASC -> "status_ASC"
  | `Status_DESC -> "status_DESC"
  | `Sum_errors_ASC -> "sum_errors_ASC"
  | `Sum_errors_DESC -> "sum_errors_DESC"
  | `Sum_requests_ASC -> "sum_requests_ASC"
  | `Sum_requests_DESC -> "sum_requests_DESC"
  | `Sum_responseBodySize_ASC -> "sum_responseBodySize_ASC"
  | `Sum_responseBodySize_DESC -> "sum_responseBodySize_DESC"
  | `Sum_wallTime_ASC -> "sum_wallTime_ASC"
  | `Sum_wallTime_DESC -> "sum_wallTime_DESC"
  | `Type_ASC -> "type_ASC"
  | `Type_DESC -> "type_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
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
  | "isPreview_ASC" -> `IsPreview_ASC
  | "isPreview_DESC" -> `IsPreview_DESC
  | "max_datetime_ASC" -> `Max_datetime_ASC
  | "max_datetime_DESC" -> `Max_datetime_DESC
  | "max_responseBodySize_ASC" -> `Max_responseBodySize_ASC
  | "max_responseBodySize_DESC" -> `Max_responseBodySize_DESC
  | "max_wallTime_ASC" -> `Max_wallTime_ASC
  | "max_wallTime_DESC" -> `Max_wallTime_DESC
  | "min_responseBodySize_ASC" -> `Min_responseBodySize_ASC
  | "min_responseBodySize_DESC" -> `Min_responseBodySize_DESC
  | "min_wallTime_ASC" -> `Min_wallTime_ASC
  | "min_wallTime_DESC" -> `Min_wallTime_DESC
  | "name_ASC" -> `Name_ASC
  | "name_DESC" -> `Name_DESC
  | "namespaceId_ASC" -> `NamespaceId_ASC
  | "namespaceId_DESC" -> `NamespaceId_DESC
  | "objectId_ASC" -> `ObjectId_ASC
  | "objectId_DESC" -> `ObjectId_DESC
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
  | "scriptName_ASC" -> `ScriptName_ASC
  | "scriptName_DESC" -> `ScriptName_DESC
  | "scriptVersion_ASC" -> `ScriptVersion_ASC
  | "scriptVersion_DESC" -> `ScriptVersion_DESC
  | "stableId_ASC" -> `StableId_ASC
  | "stableId_DESC" -> `StableId_DESC
  | "status_ASC" -> `Status_ASC
  | "status_DESC" -> `Status_DESC
  | "sum_errors_ASC" -> `Sum_errors_ASC
  | "sum_errors_DESC" -> `Sum_errors_DESC
  | "sum_requests_ASC" -> `Sum_requests_ASC
  | "sum_requests_DESC" -> `Sum_requests_DESC
  | "sum_responseBodySize_ASC" -> `Sum_responseBodySize_ASC
  | "sum_responseBodySize_DESC" -> `Sum_responseBodySize_DESC
  | "sum_wallTime_ASC" -> `Sum_wallTime_ASC
  | "sum_wallTime_DESC" -> `Sum_wallTime_DESC
  | "type_ASC" -> `Type_ASC
  | "type_DESC" -> `Type_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy"
         ~dec:of_string ~enc:to_string Jsont.string))
