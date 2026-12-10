(** The enum [AccountR2StorageAdaptiveGroupsOrderBy].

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
    - [`Max_metadataSize_ASC]: max(metadataSize) ascending
    - [`Max_metadataSize_DESC]: max(metadataSize) descending
    - [`Max_objectCount_ASC]: max(objectCount) ascending
    - [`Max_objectCount_DESC]: max(objectCount) descending
    - [`Max_payloadSize_ASC]: max(payloadSize) ascending
    - [`Max_payloadSize_DESC]: max(payloadSize) descending
    - [`Max_uploadCount_ASC]: max(uploadCount) ascending
    - [`Max_uploadCount_DESC]: max(uploadCount) descending
    - [`StorageClass_ASC]: storageClass ascending
    - [`StorageClass_DESC]: storageClass descending *)

type t = Types.account_r2_storage_adaptive_groups_order_by

let to_string : t -> string = function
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
  | `Max_metadataSize_ASC -> "max_metadataSize_ASC"
  | `Max_metadataSize_DESC -> "max_metadataSize_DESC"
  | `Max_objectCount_ASC -> "max_objectCount_ASC"
  | `Max_objectCount_DESC -> "max_objectCount_DESC"
  | `Max_payloadSize_ASC -> "max_payloadSize_ASC"
  | `Max_payloadSize_DESC -> "max_payloadSize_DESC"
  | `Max_uploadCount_ASC -> "max_uploadCount_ASC"
  | `Max_uploadCount_DESC -> "max_uploadCount_DESC"
  | `StorageClass_ASC -> "storageClass_ASC"
  | `StorageClass_DESC -> "storageClass_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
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
  | "max_metadataSize_ASC" -> `Max_metadataSize_ASC
  | "max_metadataSize_DESC" -> `Max_metadataSize_DESC
  | "max_objectCount_ASC" -> `Max_objectCount_ASC
  | "max_objectCount_DESC" -> `Max_objectCount_DESC
  | "max_payloadSize_ASC" -> `Max_payloadSize_ASC
  | "max_payloadSize_DESC" -> `Max_payloadSize_DESC
  | "max_uploadCount_ASC" -> `Max_uploadCount_ASC
  | "max_uploadCount_DESC" -> `Max_uploadCount_DESC
  | "storageClass_ASC" -> `StorageClass_ASC
  | "storageClass_DESC" -> `StorageClass_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountR2StorageAdaptiveGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
