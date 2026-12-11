(** The object type [AccountBrowserRenderingApiAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.account_browser_rendering_api_adaptive_groups_dimensions

(** End date and time of the browser session pertaining to the request *)
let browser_session_end_time : (Ptime.t, t) Selection.t =
  Field.scalar "browserSessionEndTime" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Start date and time of the browser session pertaining to the request *)
let browser_session_start_time : (Ptime.t, t) Selection.t =
  Field.scalar "browserSessionStartTime" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Job ID of a request to the Browser Run crawl endpoints *)
let crawl_job_id : (string, t) Selection.t =
  Field.scalar "crawlJobId" "string" Field.(non_null named) Jsont.string

(** The date of the event *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the event occurred *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time of the event truncated to fifteen minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time of the event truncated to five minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time of the event truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time of the event truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Browser Run REST API endpoint of the request *)
let endpoint : (string, t) Selection.t =
  Field.scalar "endpoint" "string" Field.(non_null named) Jsont.string

include (
  struct
    let request_end_time : (Ptime.t, t) Selection.t =
      Field.scalar "requestEndTime" "Time"
        Field.(non_null named)
        Scalar.date_time
  end :
    sig
      val request_end_time : (Ptime.t, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use requestEndTimestamp instead."]
      (** End date and time of the request *)
    end)

(** End date and time of the request *)
let request_end_timestamp : (Ptime.t, t) Selection.t =
  Field.scalar "requestEndTimestamp" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Browser Run REST API unique request ID *)
let request_id : (string, t) Selection.t =
  Field.scalar "requestId" "string" Field.(non_null named) Jsont.string

include (
  struct
    let request_start_time : (Ptime.t, t) Selection.t =
      Field.scalar "requestStartTime" "Time"
        Field.(non_null named)
        Scalar.date_time
  end :
    sig
      val request_start_time : (Ptime.t, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use requestStartTimestamp instead."]
      (** Start date and time of the request *)
    end)

(** Start date and time of the request *)
let request_start_timestamp : (Ptime.t, t) Selection.t =
  Field.scalar "requestStartTimestamp" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Browser session ID *)
let session_id : (string, t) Selection.t =
  Field.scalar "sessionId" "string" Field.(non_null named) Jsont.string

(** HTTP response status code *)
let status : (int64, t) Selection.t =
  Field.scalar "status" "uint64" Field.(non_null named) Scalar.int

(** Target URL of the request *)
let target_url : (string, t) Selection.t =
  Field.scalar "targetUrl" "string" Field.(non_null named) Jsont.string
