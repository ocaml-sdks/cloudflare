(** The enum [AccountD1AnalyticsAdaptiveGroupsOrderBy].

    - [`Avg_queryBatchResponseBytes_ASC]: avg(queryBatchResponseBytes) ascending
    - [`Avg_queryBatchResponseBytes_DESC]: avg(queryBatchResponseBytes)
      descending
    - [`Avg_queryBatchTimeMs_ASC]: avg(queryBatchTimeMs) ascending
    - [`Avg_queryBatchTimeMs_DESC]: avg(queryBatchTimeMs) descending
    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
    - [`Count_ASC]: count() ascending
    - [`Count_DESC]: count() descending
    - [`DatabaseId_ASC]: databaseId ascending
    - [`DatabaseId_DESC]: databaseId descending
    - [`DatabaseRole_ASC]: databaseRole ascending
    - [`DatabaseRole_DESC]: databaseRole descending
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
    - [`Quantiles_queryBatchResponseBytesP25_ASC]:
      quantiles(queryBatchResponseBytesP25) ascending
    - [`Quantiles_queryBatchResponseBytesP25_DESC]:
      quantiles(queryBatchResponseBytesP25) descending
    - [`Quantiles_queryBatchResponseBytesP50_ASC]:
      quantiles(queryBatchResponseBytesP50) ascending
    - [`Quantiles_queryBatchResponseBytesP50_DESC]:
      quantiles(queryBatchResponseBytesP50) descending
    - [`Quantiles_queryBatchResponseBytesP75_ASC]:
      quantiles(queryBatchResponseBytesP75) ascending
    - [`Quantiles_queryBatchResponseBytesP75_DESC]:
      quantiles(queryBatchResponseBytesP75) descending
    - [`Quantiles_queryBatchResponseBytesP90_ASC]:
      quantiles(queryBatchResponseBytesP90) ascending
    - [`Quantiles_queryBatchResponseBytesP90_DESC]:
      quantiles(queryBatchResponseBytesP90) descending
    - [`Quantiles_queryBatchResponseBytesP95_ASC]:
      quantiles(queryBatchResponseBytesP95) ascending
    - [`Quantiles_queryBatchResponseBytesP95_DESC]:
      quantiles(queryBatchResponseBytesP95) descending
    - [`Quantiles_queryBatchResponseBytesP999_ASC]:
      quantiles(queryBatchResponseBytesP999) ascending
    - [`Quantiles_queryBatchResponseBytesP999_DESC]:
      quantiles(queryBatchResponseBytesP999) descending
    - [`Quantiles_queryBatchResponseBytesP99_ASC]:
      quantiles(queryBatchResponseBytesP99) ascending
    - [`Quantiles_queryBatchResponseBytesP99_DESC]:
      quantiles(queryBatchResponseBytesP99) descending
    - [`Quantiles_queryBatchTimeMsP25_ASC]: quantiles(queryBatchTimeMsP25)
      ascending
    - [`Quantiles_queryBatchTimeMsP25_DESC]: quantiles(queryBatchTimeMsP25)
      descending
    - [`Quantiles_queryBatchTimeMsP50_ASC]: quantiles(queryBatchTimeMsP50)
      ascending
    - [`Quantiles_queryBatchTimeMsP50_DESC]: quantiles(queryBatchTimeMsP50)
      descending
    - [`Quantiles_queryBatchTimeMsP75_ASC]: quantiles(queryBatchTimeMsP75)
      ascending
    - [`Quantiles_queryBatchTimeMsP75_DESC]: quantiles(queryBatchTimeMsP75)
      descending
    - [`Quantiles_queryBatchTimeMsP90_ASC]: quantiles(queryBatchTimeMsP90)
      ascending
    - [`Quantiles_queryBatchTimeMsP90_DESC]: quantiles(queryBatchTimeMsP90)
      descending
    - [`Quantiles_queryBatchTimeMsP95_ASC]: quantiles(queryBatchTimeMsP95)
      ascending
    - [`Quantiles_queryBatchTimeMsP95_DESC]: quantiles(queryBatchTimeMsP95)
      descending
    - [`Quantiles_queryBatchTimeMsP999_ASC]: quantiles(queryBatchTimeMsP999)
      ascending
    - [`Quantiles_queryBatchTimeMsP999_DESC]: quantiles(queryBatchTimeMsP999)
      descending
    - [`Quantiles_queryBatchTimeMsP99_ASC]: quantiles(queryBatchTimeMsP99)
      ascending
    - [`Quantiles_queryBatchTimeMsP99_DESC]: quantiles(queryBatchTimeMsP99)
      descending
    - [`ServedByInstance_ASC]: servedByInstance ascending
    - [`ServedByInstance_DESC]: servedByInstance descending
    - [`ServedByRegion_ASC]: servedByRegion ascending
    - [`ServedByRegion_DESC]: servedByRegion descending
    - [`Sum_queryBatchResponseBytes_ASC]: sum(queryBatchResponseBytes) ascending
    - [`Sum_queryBatchResponseBytes_DESC]: sum(queryBatchResponseBytes)
      descending
    - [`Sum_readQueries_ASC]: sum(readQueries) ascending
    - [`Sum_readQueries_DESC]: sum(readQueries) descending
    - [`Sum_rowsRead_ASC]: sum(rowsRead) ascending
    - [`Sum_rowsRead_DESC]: sum(rowsRead) descending
    - [`Sum_rowsWritten_ASC]: sum(rowsWritten) ascending
    - [`Sum_rowsWritten_DESC]: sum(rowsWritten) descending
    - [`Sum_writeQueries_ASC]: sum(writeQueries) ascending
    - [`Sum_writeQueries_DESC]: sum(writeQueries) descending *)

type t = Types.account_d1_analytics_adaptive_groups_order_by

let to_string : t -> string = function
  | `Avg_queryBatchResponseBytes_ASC -> "avg_queryBatchResponseBytes_ASC"
  | `Avg_queryBatchResponseBytes_DESC -> "avg_queryBatchResponseBytes_DESC"
  | `Avg_queryBatchTimeMs_ASC -> "avg_queryBatchTimeMs_ASC"
  | `Avg_queryBatchTimeMs_DESC -> "avg_queryBatchTimeMs_DESC"
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
  | `Count_ASC -> "count_ASC"
  | `Count_DESC -> "count_DESC"
  | `DatabaseId_ASC -> "databaseId_ASC"
  | `DatabaseId_DESC -> "databaseId_DESC"
  | `DatabaseRole_ASC -> "databaseRole_ASC"
  | `DatabaseRole_DESC -> "databaseRole_DESC"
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
  | `Quantiles_queryBatchResponseBytesP25_ASC ->
      "quantiles_queryBatchResponseBytesP25_ASC"
  | `Quantiles_queryBatchResponseBytesP25_DESC ->
      "quantiles_queryBatchResponseBytesP25_DESC"
  | `Quantiles_queryBatchResponseBytesP50_ASC ->
      "quantiles_queryBatchResponseBytesP50_ASC"
  | `Quantiles_queryBatchResponseBytesP50_DESC ->
      "quantiles_queryBatchResponseBytesP50_DESC"
  | `Quantiles_queryBatchResponseBytesP75_ASC ->
      "quantiles_queryBatchResponseBytesP75_ASC"
  | `Quantiles_queryBatchResponseBytesP75_DESC ->
      "quantiles_queryBatchResponseBytesP75_DESC"
  | `Quantiles_queryBatchResponseBytesP90_ASC ->
      "quantiles_queryBatchResponseBytesP90_ASC"
  | `Quantiles_queryBatchResponseBytesP90_DESC ->
      "quantiles_queryBatchResponseBytesP90_DESC"
  | `Quantiles_queryBatchResponseBytesP95_ASC ->
      "quantiles_queryBatchResponseBytesP95_ASC"
  | `Quantiles_queryBatchResponseBytesP95_DESC ->
      "quantiles_queryBatchResponseBytesP95_DESC"
  | `Quantiles_queryBatchResponseBytesP999_ASC ->
      "quantiles_queryBatchResponseBytesP999_ASC"
  | `Quantiles_queryBatchResponseBytesP999_DESC ->
      "quantiles_queryBatchResponseBytesP999_DESC"
  | `Quantiles_queryBatchResponseBytesP99_ASC ->
      "quantiles_queryBatchResponseBytesP99_ASC"
  | `Quantiles_queryBatchResponseBytesP99_DESC ->
      "quantiles_queryBatchResponseBytesP99_DESC"
  | `Quantiles_queryBatchTimeMsP25_ASC -> "quantiles_queryBatchTimeMsP25_ASC"
  | `Quantiles_queryBatchTimeMsP25_DESC -> "quantiles_queryBatchTimeMsP25_DESC"
  | `Quantiles_queryBatchTimeMsP50_ASC -> "quantiles_queryBatchTimeMsP50_ASC"
  | `Quantiles_queryBatchTimeMsP50_DESC -> "quantiles_queryBatchTimeMsP50_DESC"
  | `Quantiles_queryBatchTimeMsP75_ASC -> "quantiles_queryBatchTimeMsP75_ASC"
  | `Quantiles_queryBatchTimeMsP75_DESC -> "quantiles_queryBatchTimeMsP75_DESC"
  | `Quantiles_queryBatchTimeMsP90_ASC -> "quantiles_queryBatchTimeMsP90_ASC"
  | `Quantiles_queryBatchTimeMsP90_DESC -> "quantiles_queryBatchTimeMsP90_DESC"
  | `Quantiles_queryBatchTimeMsP95_ASC -> "quantiles_queryBatchTimeMsP95_ASC"
  | `Quantiles_queryBatchTimeMsP95_DESC -> "quantiles_queryBatchTimeMsP95_DESC"
  | `Quantiles_queryBatchTimeMsP999_ASC -> "quantiles_queryBatchTimeMsP999_ASC"
  | `Quantiles_queryBatchTimeMsP999_DESC ->
      "quantiles_queryBatchTimeMsP999_DESC"
  | `Quantiles_queryBatchTimeMsP99_ASC -> "quantiles_queryBatchTimeMsP99_ASC"
  | `Quantiles_queryBatchTimeMsP99_DESC -> "quantiles_queryBatchTimeMsP99_DESC"
  | `ServedByInstance_ASC -> "servedByInstance_ASC"
  | `ServedByInstance_DESC -> "servedByInstance_DESC"
  | `ServedByRegion_ASC -> "servedByRegion_ASC"
  | `ServedByRegion_DESC -> "servedByRegion_DESC"
  | `Sum_queryBatchResponseBytes_ASC -> "sum_queryBatchResponseBytes_ASC"
  | `Sum_queryBatchResponseBytes_DESC -> "sum_queryBatchResponseBytes_DESC"
  | `Sum_readQueries_ASC -> "sum_readQueries_ASC"
  | `Sum_readQueries_DESC -> "sum_readQueries_DESC"
  | `Sum_rowsRead_ASC -> "sum_rowsRead_ASC"
  | `Sum_rowsRead_DESC -> "sum_rowsRead_DESC"
  | `Sum_rowsWritten_ASC -> "sum_rowsWritten_ASC"
  | `Sum_rowsWritten_DESC -> "sum_rowsWritten_DESC"
  | `Sum_writeQueries_ASC -> "sum_writeQueries_ASC"
  | `Sum_writeQueries_DESC -> "sum_writeQueries_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "avg_queryBatchResponseBytes_ASC" -> `Avg_queryBatchResponseBytes_ASC
  | "avg_queryBatchResponseBytes_DESC" -> `Avg_queryBatchResponseBytes_DESC
  | "avg_queryBatchTimeMs_ASC" -> `Avg_queryBatchTimeMs_ASC
  | "avg_queryBatchTimeMs_DESC" -> `Avg_queryBatchTimeMs_DESC
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
  | "count_ASC" -> `Count_ASC
  | "count_DESC" -> `Count_DESC
  | "databaseId_ASC" -> `DatabaseId_ASC
  | "databaseId_DESC" -> `DatabaseId_DESC
  | "databaseRole_ASC" -> `DatabaseRole_ASC
  | "databaseRole_DESC" -> `DatabaseRole_DESC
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
  | "quantiles_queryBatchResponseBytesP25_ASC" ->
      `Quantiles_queryBatchResponseBytesP25_ASC
  | "quantiles_queryBatchResponseBytesP25_DESC" ->
      `Quantiles_queryBatchResponseBytesP25_DESC
  | "quantiles_queryBatchResponseBytesP50_ASC" ->
      `Quantiles_queryBatchResponseBytesP50_ASC
  | "quantiles_queryBatchResponseBytesP50_DESC" ->
      `Quantiles_queryBatchResponseBytesP50_DESC
  | "quantiles_queryBatchResponseBytesP75_ASC" ->
      `Quantiles_queryBatchResponseBytesP75_ASC
  | "quantiles_queryBatchResponseBytesP75_DESC" ->
      `Quantiles_queryBatchResponseBytesP75_DESC
  | "quantiles_queryBatchResponseBytesP90_ASC" ->
      `Quantiles_queryBatchResponseBytesP90_ASC
  | "quantiles_queryBatchResponseBytesP90_DESC" ->
      `Quantiles_queryBatchResponseBytesP90_DESC
  | "quantiles_queryBatchResponseBytesP95_ASC" ->
      `Quantiles_queryBatchResponseBytesP95_ASC
  | "quantiles_queryBatchResponseBytesP95_DESC" ->
      `Quantiles_queryBatchResponseBytesP95_DESC
  | "quantiles_queryBatchResponseBytesP999_ASC" ->
      `Quantiles_queryBatchResponseBytesP999_ASC
  | "quantiles_queryBatchResponseBytesP999_DESC" ->
      `Quantiles_queryBatchResponseBytesP999_DESC
  | "quantiles_queryBatchResponseBytesP99_ASC" ->
      `Quantiles_queryBatchResponseBytesP99_ASC
  | "quantiles_queryBatchResponseBytesP99_DESC" ->
      `Quantiles_queryBatchResponseBytesP99_DESC
  | "quantiles_queryBatchTimeMsP25_ASC" -> `Quantiles_queryBatchTimeMsP25_ASC
  | "quantiles_queryBatchTimeMsP25_DESC" -> `Quantiles_queryBatchTimeMsP25_DESC
  | "quantiles_queryBatchTimeMsP50_ASC" -> `Quantiles_queryBatchTimeMsP50_ASC
  | "quantiles_queryBatchTimeMsP50_DESC" -> `Quantiles_queryBatchTimeMsP50_DESC
  | "quantiles_queryBatchTimeMsP75_ASC" -> `Quantiles_queryBatchTimeMsP75_ASC
  | "quantiles_queryBatchTimeMsP75_DESC" -> `Quantiles_queryBatchTimeMsP75_DESC
  | "quantiles_queryBatchTimeMsP90_ASC" -> `Quantiles_queryBatchTimeMsP90_ASC
  | "quantiles_queryBatchTimeMsP90_DESC" -> `Quantiles_queryBatchTimeMsP90_DESC
  | "quantiles_queryBatchTimeMsP95_ASC" -> `Quantiles_queryBatchTimeMsP95_ASC
  | "quantiles_queryBatchTimeMsP95_DESC" -> `Quantiles_queryBatchTimeMsP95_DESC
  | "quantiles_queryBatchTimeMsP999_ASC" -> `Quantiles_queryBatchTimeMsP999_ASC
  | "quantiles_queryBatchTimeMsP999_DESC" ->
      `Quantiles_queryBatchTimeMsP999_DESC
  | "quantiles_queryBatchTimeMsP99_ASC" -> `Quantiles_queryBatchTimeMsP99_ASC
  | "quantiles_queryBatchTimeMsP99_DESC" -> `Quantiles_queryBatchTimeMsP99_DESC
  | "servedByInstance_ASC" -> `ServedByInstance_ASC
  | "servedByInstance_DESC" -> `ServedByInstance_DESC
  | "servedByRegion_ASC" -> `ServedByRegion_ASC
  | "servedByRegion_DESC" -> `ServedByRegion_DESC
  | "sum_queryBatchResponseBytes_ASC" -> `Sum_queryBatchResponseBytes_ASC
  | "sum_queryBatchResponseBytes_DESC" -> `Sum_queryBatchResponseBytes_DESC
  | "sum_readQueries_ASC" -> `Sum_readQueries_ASC
  | "sum_readQueries_DESC" -> `Sum_readQueries_DESC
  | "sum_rowsRead_ASC" -> `Sum_rowsRead_ASC
  | "sum_rowsRead_DESC" -> `Sum_rowsRead_DESC
  | "sum_rowsWritten_ASC" -> `Sum_rowsWritten_ASC
  | "sum_rowsWritten_DESC" -> `Sum_rowsWritten_DESC
  | "sum_writeQueries_ASC" -> `Sum_writeQueries_ASC
  | "sum_writeQueries_DESC" -> `Sum_writeQueries_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountD1AnalyticsAdaptiveGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
