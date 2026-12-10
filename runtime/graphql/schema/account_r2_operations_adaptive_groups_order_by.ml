(** The enum [AccountR2OperationsAdaptiveGroupsOrderBy].

    - [`ActionStatus_ASC]: actionStatus ascending
    - [`ActionStatus_DESC]: actionStatus descending
    - [`ActionType_ASC]: actionType ascending
    - [`ActionType_DESC]: actionType descending
    - [`BucketName_ASC]: bucketName ascending
    - [`BucketName_DESC]: bucketName descending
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
    - [`Datetime_ASC]: datetime ascending
    - [`Datetime_DESC]: datetime descending
    - [`EyeballRegion_ASC]: eyeballRegion ascending
    - [`EyeballRegion_DESC]: eyeballRegion descending
    - [`ObjectName_ASC]: objectName ascending
    - [`ObjectName_DESC]: objectName descending
    - [`Quantiles_responseTimeMsP25_ASC]: quantiles(responseTimeMsP25) ascending
    - [`Quantiles_responseTimeMsP25_DESC]: quantiles(responseTimeMsP25)
      descending
    - [`Quantiles_responseTimeMsP50_ASC]: quantiles(responseTimeMsP50) ascending
    - [`Quantiles_responseTimeMsP50_DESC]: quantiles(responseTimeMsP50)
      descending
    - [`Quantiles_responseTimeMsP75_ASC]: quantiles(responseTimeMsP75) ascending
    - [`Quantiles_responseTimeMsP75_DESC]: quantiles(responseTimeMsP75)
      descending
    - [`Quantiles_responseTimeMsP90_ASC]: quantiles(responseTimeMsP90) ascending
    - [`Quantiles_responseTimeMsP90_DESC]: quantiles(responseTimeMsP90)
      descending
    - [`Quantiles_responseTimeMsP95_ASC]: quantiles(responseTimeMsP95) ascending
    - [`Quantiles_responseTimeMsP95_DESC]: quantiles(responseTimeMsP95)
      descending
    - [`Quantiles_responseTimeMsP999_ASC]: quantiles(responseTimeMsP999)
      ascending
    - [`Quantiles_responseTimeMsP999_DESC]: quantiles(responseTimeMsP999)
      descending
    - [`Quantiles_responseTimeMsP99_ASC]: quantiles(responseTimeMsP99) ascending
    - [`Quantiles_responseTimeMsP99_DESC]: quantiles(responseTimeMsP99)
      descending
    - [`ResponseStatusCode_ASC]: responseStatusCode ascending
    - [`ResponseStatusCode_DESC]: responseStatusCode descending
    - [`StorageClass_ASC]: storageClass ascending
    - [`StorageClass_DESC]: storageClass descending
    - [`Sum_requests_ASC]: sum(requests) ascending
    - [`Sum_requests_DESC]: sum(requests) descending
    - [`Sum_responseBytes_ASC]: sum(responseBytes) ascending
    - [`Sum_responseBytes_DESC]: sum(responseBytes) descending
    - [`Sum_responseObjectSize_ASC]: sum(responseObjectSize) ascending
    - [`Sum_responseObjectSize_DESC]: sum(responseObjectSize) descending *)

type t = Types.account_r2_operations_adaptive_groups_order_by

let to_string : t -> string = function
  | `ActionStatus_ASC -> "actionStatus_ASC"
  | `ActionStatus_DESC -> "actionStatus_DESC"
  | `ActionType_ASC -> "actionType_ASC"
  | `ActionType_DESC -> "actionType_DESC"
  | `BucketName_ASC -> "bucketName_ASC"
  | `BucketName_DESC -> "bucketName_DESC"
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
  | `Datetime_ASC -> "datetime_ASC"
  | `Datetime_DESC -> "datetime_DESC"
  | `EyeballRegion_ASC -> "eyeballRegion_ASC"
  | `EyeballRegion_DESC -> "eyeballRegion_DESC"
  | `ObjectName_ASC -> "objectName_ASC"
  | `ObjectName_DESC -> "objectName_DESC"
  | `Quantiles_responseTimeMsP25_ASC -> "quantiles_responseTimeMsP25_ASC"
  | `Quantiles_responseTimeMsP25_DESC -> "quantiles_responseTimeMsP25_DESC"
  | `Quantiles_responseTimeMsP50_ASC -> "quantiles_responseTimeMsP50_ASC"
  | `Quantiles_responseTimeMsP50_DESC -> "quantiles_responseTimeMsP50_DESC"
  | `Quantiles_responseTimeMsP75_ASC -> "quantiles_responseTimeMsP75_ASC"
  | `Quantiles_responseTimeMsP75_DESC -> "quantiles_responseTimeMsP75_DESC"
  | `Quantiles_responseTimeMsP90_ASC -> "quantiles_responseTimeMsP90_ASC"
  | `Quantiles_responseTimeMsP90_DESC -> "quantiles_responseTimeMsP90_DESC"
  | `Quantiles_responseTimeMsP95_ASC -> "quantiles_responseTimeMsP95_ASC"
  | `Quantiles_responseTimeMsP95_DESC -> "quantiles_responseTimeMsP95_DESC"
  | `Quantiles_responseTimeMsP999_ASC -> "quantiles_responseTimeMsP999_ASC"
  | `Quantiles_responseTimeMsP999_DESC -> "quantiles_responseTimeMsP999_DESC"
  | `Quantiles_responseTimeMsP99_ASC -> "quantiles_responseTimeMsP99_ASC"
  | `Quantiles_responseTimeMsP99_DESC -> "quantiles_responseTimeMsP99_DESC"
  | `ResponseStatusCode_ASC -> "responseStatusCode_ASC"
  | `ResponseStatusCode_DESC -> "responseStatusCode_DESC"
  | `StorageClass_ASC -> "storageClass_ASC"
  | `StorageClass_DESC -> "storageClass_DESC"
  | `Sum_requests_ASC -> "sum_requests_ASC"
  | `Sum_requests_DESC -> "sum_requests_DESC"
  | `Sum_responseBytes_ASC -> "sum_responseBytes_ASC"
  | `Sum_responseBytes_DESC -> "sum_responseBytes_DESC"
  | `Sum_responseObjectSize_ASC -> "sum_responseObjectSize_ASC"
  | `Sum_responseObjectSize_DESC -> "sum_responseObjectSize_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "actionStatus_ASC" -> `ActionStatus_ASC
  | "actionStatus_DESC" -> `ActionStatus_DESC
  | "actionType_ASC" -> `ActionType_ASC
  | "actionType_DESC" -> `ActionType_DESC
  | "bucketName_ASC" -> `BucketName_ASC
  | "bucketName_DESC" -> `BucketName_DESC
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
  | "datetime_ASC" -> `Datetime_ASC
  | "datetime_DESC" -> `Datetime_DESC
  | "eyeballRegion_ASC" -> `EyeballRegion_ASC
  | "eyeballRegion_DESC" -> `EyeballRegion_DESC
  | "objectName_ASC" -> `ObjectName_ASC
  | "objectName_DESC" -> `ObjectName_DESC
  | "quantiles_responseTimeMsP25_ASC" -> `Quantiles_responseTimeMsP25_ASC
  | "quantiles_responseTimeMsP25_DESC" -> `Quantiles_responseTimeMsP25_DESC
  | "quantiles_responseTimeMsP50_ASC" -> `Quantiles_responseTimeMsP50_ASC
  | "quantiles_responseTimeMsP50_DESC" -> `Quantiles_responseTimeMsP50_DESC
  | "quantiles_responseTimeMsP75_ASC" -> `Quantiles_responseTimeMsP75_ASC
  | "quantiles_responseTimeMsP75_DESC" -> `Quantiles_responseTimeMsP75_DESC
  | "quantiles_responseTimeMsP90_ASC" -> `Quantiles_responseTimeMsP90_ASC
  | "quantiles_responseTimeMsP90_DESC" -> `Quantiles_responseTimeMsP90_DESC
  | "quantiles_responseTimeMsP95_ASC" -> `Quantiles_responseTimeMsP95_ASC
  | "quantiles_responseTimeMsP95_DESC" -> `Quantiles_responseTimeMsP95_DESC
  | "quantiles_responseTimeMsP999_ASC" -> `Quantiles_responseTimeMsP999_ASC
  | "quantiles_responseTimeMsP999_DESC" -> `Quantiles_responseTimeMsP999_DESC
  | "quantiles_responseTimeMsP99_ASC" -> `Quantiles_responseTimeMsP99_ASC
  | "quantiles_responseTimeMsP99_DESC" -> `Quantiles_responseTimeMsP99_DESC
  | "responseStatusCode_ASC" -> `ResponseStatusCode_ASC
  | "responseStatusCode_DESC" -> `ResponseStatusCode_DESC
  | "storageClass_ASC" -> `StorageClass_ASC
  | "storageClass_DESC" -> `StorageClass_DESC
  | "sum_requests_ASC" -> `Sum_requests_ASC
  | "sum_requests_DESC" -> `Sum_requests_DESC
  | "sum_responseBytes_ASC" -> `Sum_responseBytes_ASC
  | "sum_responseBytes_DESC" -> `Sum_responseBytes_DESC
  | "sum_responseObjectSize_ASC" -> `Sum_responseObjectSize_ASC
  | "sum_responseObjectSize_DESC" -> `Sum_responseObjectSize_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountR2OperationsAdaptiveGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
