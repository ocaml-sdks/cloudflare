(** The object type [AccountWorkersInvocationsAdaptiveDimensions]. *)

open Graphql_select

type t = Types.account_workers_invocations_adaptive_dimensions

(** Cache status for cache-enabled Worker invocation, if applicable *)
let cache_status : (string, t) Selection.t =
  Field.scalar "cacheStatus" "string" Field.(non_null named) Jsont.string

(** IATA airport code for the Cloudflare datacenter where the script ran. *)
let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** Request datetime, truncated to start of a day *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Request datetime *)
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

(** Request datetime, truncated to start of an hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of an minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** Request datetime, truncated to start of six hour window *)
let datetime_six_hours : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeSixHours" "Time" Field.(non_null named) Scalar.date_time

(** The name of the script's dispatch namespace *)
let dispatch_namespace_name : (string, t) Selection.t =
  Field.scalar "dispatchNamespaceName" "string"
    Field.(non_null named)
    Jsont.string

(** The name of the script environment *)
let environment_name : (string, t) Selection.t =
  Field.scalar "environmentName" "string" Field.(non_null named) Jsont.string

(** How the Worker was invoked: fetch, rpc, cron, alarm, queue, email, tail,
    websocket (Durable Object hibernatable WebSocket event), connectTcp (TCP
    connection to the connect handler) or connectUdp (UDP flow to the connect
    handler). unknown for other invocation types and for data before this field
    was added. *)
let event_type : (string, t) Selection.t =
  Field.scalar "eventType" "string" Field.(non_null named) Jsont.string

(** HTTP status code the Worker responded with. 0 if the invocation was not an
    HTTP request or the Worker did not send a response. *)
let http_response_status : (int, t) Selection.t =
  Field.scalar "httpResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** Whether the request is from a Dispatch Worker. Non-zero if true *)
let is_dispatcher : (int, t) Selection.t =
  Field.scalar "isDispatcher" "uint8" Field.(non_null named) Jsont.int

(** Whether this invocation is for a preview. 1 if preview, 0 if not. *)
let is_preview : (int, t) Selection.t =
  Field.scalar "isPreview" "uint8" Field.(non_null named) Jsont.int

(** The name (slug) of the preview script. Requires an exact scriptName filter.
*)
let preview_slug : (string, t) Selection.t =
  Field.scalar "previewSlug" "string" Field.(non_null named) Jsont.string

(** The name of the script *)
let script_name : (string, t) Selection.t =
  Field.scalar "scriptName" "string" Field.(non_null named) Jsont.string

(** The unique tag of the script *)
let script_tag : (string, t) Selection.t =
  Field.scalar "scriptTag" "string" Field.(non_null named) Jsont.string

(** The version of the Worker *)
let script_version : (string, t) Selection.t =
  Field.scalar "scriptVersion" "string" Field.(non_null named) Jsont.string

(** Status of the worker invocation *)
let status : (string, t) Selection.t =
  Field.scalar "status" "string" Field.(non_null named) Jsont.string

(** Beta. Value of a specific resource tag on the Worker when the invocation was
    recorded. Returns an empty string when the tag is absent or its value is
    empty. Requires the name argument. *)
let tag ?name () : (string, t) Selection.t =
  Field.scalar "tag" "string"
    Field.(non_null named)
    ~args:[ Field.opt "name" "string" Jsont.string name ]
    Jsont.string

(** Usage model of the worker invocation *)
let usage_model : (string, t) Selection.t =
  Field.scalar "usageModel" "string" Field.(non_null named) Jsont.string
