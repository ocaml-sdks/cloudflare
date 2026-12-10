(** The enum [AccountKvStorageAdaptiveGroupsOrderBy].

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
    - [`Max_byteCount_ASC]: max(byteCount) ascending
    - [`Max_byteCount_DESC]: max(byteCount) descending
    - [`Max_keyCount_ASC]: max(keyCount) ascending
    - [`Max_keyCount_DESC]: max(keyCount) descending
    - [`NamespaceId_ASC]: namespaceId ascending
    - [`NamespaceId_DESC]: namespaceId descending *)

type t = Types.account_kv_storage_adaptive_groups_order_by

let to_string : t -> string = function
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
  | `Max_byteCount_ASC -> "max_byteCount_ASC"
  | `Max_byteCount_DESC -> "max_byteCount_DESC"
  | `Max_keyCount_ASC -> "max_keyCount_ASC"
  | `Max_keyCount_DESC -> "max_keyCount_DESC"
  | `NamespaceId_ASC -> "namespaceId_ASC"
  | `NamespaceId_DESC -> "namespaceId_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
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
  | "max_byteCount_ASC" -> `Max_byteCount_ASC
  | "max_byteCount_DESC" -> `Max_byteCount_DESC
  | "max_keyCount_ASC" -> `Max_keyCount_ASC
  | "max_keyCount_DESC" -> `Max_keyCount_DESC
  | "namespaceId_ASC" -> `NamespaceId_ASC
  | "namespaceId_DESC" -> `NamespaceId_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountKvStorageAdaptiveGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
