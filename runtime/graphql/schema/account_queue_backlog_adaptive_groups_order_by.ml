(** The enum [AccountQueueBacklogAdaptiveGroupsOrderBy].

    - [`Avg_bytes_ASC]: avg(bytes) ascending
    - [`Avg_bytes_DESC]: avg(bytes) descending
    - [`Avg_messages_ASC]: avg(messages) ascending
    - [`Avg_messages_DESC]: avg(messages) descending
    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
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
    - [`QueueId_ASC]: queueId ascending
    - [`QueueId_DESC]: queueId descending *)

type t = Types.account_queue_backlog_adaptive_groups_order_by

let to_string : t -> string = function
  | `Avg_bytes_ASC -> "avg_bytes_ASC"
  | `Avg_bytes_DESC -> "avg_bytes_DESC"
  | `Avg_messages_ASC -> "avg_messages_ASC"
  | `Avg_messages_DESC -> "avg_messages_DESC"
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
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
  | `QueueId_ASC -> "queueId_ASC"
  | `QueueId_DESC -> "queueId_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "avg_bytes_ASC" -> `Avg_bytes_ASC
  | "avg_bytes_DESC" -> `Avg_bytes_DESC
  | "avg_messages_ASC" -> `Avg_messages_ASC
  | "avg_messages_DESC" -> `Avg_messages_DESC
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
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
  | "queueId_ASC" -> `QueueId_ASC
  | "queueId_DESC" -> `QueueId_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountQueueBacklogAdaptiveGroupsOrderBy" ~dec:of_string
         ~enc:to_string Jsont.string))
