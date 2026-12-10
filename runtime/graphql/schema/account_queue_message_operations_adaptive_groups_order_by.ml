(** The enum [AccountQueueMessageOperationsAdaptiveGroupsOrderBy].

    - [`ActionType_ASC]: actionType ascending
    - [`ActionType_DESC]: actionType descending
    - [`Avg_lagTime_ASC]: avg(lagTime) ascending
    - [`Avg_lagTime_DESC]: avg(lagTime) descending
    - [`Avg_retryCount_ASC]: avg(retryCount) ascending
    - [`Avg_retryCount_DESC]: avg(retryCount) descending
    - [`Avg_sampleInterval_ASC]: avg(sampleInterval) ascending
    - [`Avg_sampleInterval_DESC]: avg(sampleInterval) descending
    - [`ConsumerType_ASC]: consumerType ascending
    - [`ConsumerType_DESC]: consumerType descending
    - [`Count_ASC]: count() ascending
    - [`Count_DESC]: count() descending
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
    - [`Max_messageSize_ASC]: max(messageSize) ascending
    - [`Max_messageSize_DESC]: max(messageSize) descending
    - [`Outcome_ASC]: outcome ascending
    - [`Outcome_DESC]: outcome descending
    - [`QueueId_ASC]: queueId ascending
    - [`QueueId_DESC]: queueId descending
    - [`Sum_billableOperations_ASC]: sum(billableOperations) ascending
    - [`Sum_billableOperations_DESC]: sum(billableOperations) descending
    - [`Sum_bytes_ASC]: sum(bytes) ascending
    - [`Sum_bytes_DESC]: sum(bytes) descending *)

type t = Types.account_queue_message_operations_adaptive_groups_order_by

let to_string : t -> string = function
  | `ActionType_ASC -> "actionType_ASC"
  | `ActionType_DESC -> "actionType_DESC"
  | `Avg_lagTime_ASC -> "avg_lagTime_ASC"
  | `Avg_lagTime_DESC -> "avg_lagTime_DESC"
  | `Avg_retryCount_ASC -> "avg_retryCount_ASC"
  | `Avg_retryCount_DESC -> "avg_retryCount_DESC"
  | `Avg_sampleInterval_ASC -> "avg_sampleInterval_ASC"
  | `Avg_sampleInterval_DESC -> "avg_sampleInterval_DESC"
  | `ConsumerType_ASC -> "consumerType_ASC"
  | `ConsumerType_DESC -> "consumerType_DESC"
  | `Count_ASC -> "count_ASC"
  | `Count_DESC -> "count_DESC"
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
  | `Max_messageSize_ASC -> "max_messageSize_ASC"
  | `Max_messageSize_DESC -> "max_messageSize_DESC"
  | `Outcome_ASC -> "outcome_ASC"
  | `Outcome_DESC -> "outcome_DESC"
  | `QueueId_ASC -> "queueId_ASC"
  | `QueueId_DESC -> "queueId_DESC"
  | `Sum_billableOperations_ASC -> "sum_billableOperations_ASC"
  | `Sum_billableOperations_DESC -> "sum_billableOperations_DESC"
  | `Sum_bytes_ASC -> "sum_bytes_ASC"
  | `Sum_bytes_DESC -> "sum_bytes_DESC"
  | `Unknown s -> s

let of_string : string -> t = function
  | "actionType_ASC" -> `ActionType_ASC
  | "actionType_DESC" -> `ActionType_DESC
  | "avg_lagTime_ASC" -> `Avg_lagTime_ASC
  | "avg_lagTime_DESC" -> `Avg_lagTime_DESC
  | "avg_retryCount_ASC" -> `Avg_retryCount_ASC
  | "avg_retryCount_DESC" -> `Avg_retryCount_DESC
  | "avg_sampleInterval_ASC" -> `Avg_sampleInterval_ASC
  | "avg_sampleInterval_DESC" -> `Avg_sampleInterval_DESC
  | "consumerType_ASC" -> `ConsumerType_ASC
  | "consumerType_DESC" -> `ConsumerType_DESC
  | "count_ASC" -> `Count_ASC
  | "count_DESC" -> `Count_DESC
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
  | "max_messageSize_ASC" -> `Max_messageSize_ASC
  | "max_messageSize_DESC" -> `Max_messageSize_DESC
  | "outcome_ASC" -> `Outcome_ASC
  | "outcome_DESC" -> `Outcome_DESC
  | "queueId_ASC" -> `QueueId_ASC
  | "queueId_DESC" -> `QueueId_DESC
  | "sum_billableOperations_ASC" -> `Sum_billableOperations_ASC
  | "sum_billableOperations_DESC" -> `Sum_billableOperations_DESC
  | "sum_bytes_ASC" -> `Sum_bytes_ASC
  | "sum_bytes_DESC" -> `Sum_bytes_DESC
  | s -> `Unknown s

let jsont : t Jsont.t =
  Jsont.rec'
    (lazy
      (Jsont.map ~kind:"AccountQueueMessageOperationsAdaptiveGroupsOrderBy"
         ~dec:of_string ~enc:to_string Jsont.string))
