open Graphql_select

let path = "/graphql"

let op ?operation_name ?variables ~query data =
  Graphql_select_openapi.op ~path ?operation_name ?variables ~query data

let query ?operation_name q = Graphql_select_openapi.Query.op ~path ?operation_name q

(* Cloudflare's scalars: uint64 as a JSON number, Date as YYYY-MM-DD,
   Time as RFC 3339, float64 as a number. *)
let uint64 = Scalar.big_int
let date = Scalar.date
let time = Scalar.date_time

type viewer
type account
type workers_invocations
type workers_invocations_sum
type workers_invocations_dimensions
type zone
type http_requests_1d
type http_requests_1d_sum
type http_requests_1d_uniq
type http_requests_1d_dimensions

module Workers_invocations = struct
  type t = workers_invocations

  module Sum = struct
    type t = workers_invocations_sum

    let field name = Field.scalar name "uint64" Field.(non_null named) uint64
    let requests : (int64, t) Selection.t = field "requests"
    let errors : (int64, t) Selection.t = field "errors"
    let subrequests : (int64, t) Selection.t = field "subrequests"
    let cpu_time_us : (int64, t) Selection.t = field "cpuTimeUs"
    let wall_time : (int64, t) Selection.t = field "wallTime"
    let duration : (float, t) Selection.t = Field.scalar "duration" "float64" Field.(non_null named) Jsont.number
  end

  module Dimensions = struct
    type t = workers_invocations_dimensions

    let date : (Ptime.date, t) Selection.t = Field.scalar "date" "Date" Field.(non_null named) date
    let datetime_hour : (Ptime.t, t) Selection.t = Field.scalar "datetimeHour" "Time" Field.(non_null named) time

    let string name : (string, t) Selection.t = Field.scalar name "string" Field.(non_null named) Jsont.string
    let script_name = string "scriptName"
    let status = string "status"
  end

  type filter = [ `Filter ] Input.t

  let filter ?date ?date_geq ?date_leq ?datetime_geq ?script_name () : filter =
    Input.make
      [
        Input.opt "date" Scalar.date date;
        Input.opt "date_geq" Scalar.date date_geq;
        Input.opt "date_leq" Scalar.date date_leq;
        Input.opt "datetime_geq" Scalar.date_time datetime_geq;
        Input.opt "scriptName" Jsont.string script_name;
      ]

  type order_by =
    [ `Date_asc
    | `Date_desc
    | `Datetime_hour_asc
    | `Datetime_hour_desc
    | `Script_name_asc
    | `Script_name_desc
    | `Sum_requests_asc
    | `Sum_requests_desc
    | `Sum_errors_asc
    | `Sum_errors_desc ]

  let order_by_jsont : order_by Jsont.t =
    Jsont.enum ~kind:"AccountWorkersInvocationsAdaptiveOrderBy"
      [
        ("date_ASC", `Date_asc);
        ("date_DESC", `Date_desc);
        ("datetimeHour_ASC", `Datetime_hour_asc);
        ("datetimeHour_DESC", `Datetime_hour_desc);
        ("scriptName_ASC", `Script_name_asc);
        ("scriptName_DESC", `Script_name_desc);
        ("sum_requests_ASC", `Sum_requests_asc);
        ("sum_requests_DESC", `Sum_requests_desc);
        ("sum_errors_ASC", `Sum_errors_asc);
        ("sum_errors_DESC", `Sum_errors_desc);
      ]

  let sum sel : ('a option, t) Selection.t = Field.obj "sum" "AccountWorkersInvocationsAdaptiveSum" Field.named sel

  let dimensions sel : ('a option, t) Selection.t =
    Field.obj "dimensions" "AccountWorkersInvocationsAdaptiveDimensions" Field.named sel
end

module Account = struct
  type t = account

  let account_tag : (string, t) Selection.t = Field.scalar "accountTag" "string" Field.(non_null named) Jsont.string

  let workers_invocations ?order_by ~limit ~(filter : Workers_invocations.filter) sel :
      ('a list, t) Selection.t =
    Field.obj "workersInvocationsAdaptive" "AccountWorkersInvocationsAdaptive"
      Field.(non_null (list (non_null named)))
      ~args:
        [
          Field.arg "filter" "AccountWorkersInvocationsAdaptiveFilter_InputObject!" Input.jsont filter;
          Field.arg "limit" "uint64!" Jsont.int limit;
          Field.opt "orderBy" "[AccountWorkersInvocationsAdaptiveOrderBy!]"
            (Jsont.list Workers_invocations.order_by_jsont) order_by;
        ]
      sel
end

module Http_requests_1d = struct
  type t = http_requests_1d

  module Sum = struct
    type t = http_requests_1d_sum

    let field name : (int64, t) Selection.t = Field.scalar name "uint64" Field.(non_null named) uint64
    let requests = field "requests"
    let bytes = field "bytes"
    let cached_requests = field "cachedRequests"
    let cached_bytes = field "cachedBytes"
    let encrypted_requests = field "encryptedRequests"
    let page_views = field "pageViews"
    let threats = field "threats"
  end

  module Uniq = struct
    type t = http_requests_1d_uniq

    let uniques : (int64, t) Selection.t = Field.scalar "uniques" "uint64" Field.(non_null named) uint64
  end

  module Dimensions = struct
    type t = http_requests_1d_dimensions

    let date : (Ptime.date, t) Selection.t = Field.scalar "date" "Date" Field.(non_null named) Scalar.date
  end

  type filter = [ `Filter ] Input.t

  let filter ?date ?date_geq ?date_leq () : filter =
    Input.make
      [
        Input.opt "date" Scalar.date date;
        Input.opt "date_geq" Scalar.date date_geq;
        Input.opt "date_leq" Scalar.date date_leq;
      ]

  type order_by =
    [ `Date_asc
    | `Date_desc
    | `Sum_requests_asc
    | `Sum_requests_desc
    | `Sum_bytes_asc
    | `Sum_bytes_desc
    | `Uniq_uniques_asc
    | `Uniq_uniques_desc ]

  let order_by_jsont : order_by Jsont.t =
    Jsont.enum ~kind:"ZoneHttpRequests1dGroupsOrderBy"
      [
        ("date_ASC", `Date_asc);
        ("date_DESC", `Date_desc);
        ("sum_requests_ASC", `Sum_requests_asc);
        ("sum_requests_DESC", `Sum_requests_desc);
        ("sum_bytes_ASC", `Sum_bytes_asc);
        ("sum_bytes_DESC", `Sum_bytes_desc);
        ("uniq_uniques_ASC", `Uniq_uniques_asc);
        ("uniq_uniques_DESC", `Uniq_uniques_desc);
      ]

  let sum sel : ('a option, t) Selection.t = Field.obj "sum" "ZoneHttpRequests1dGroupsSum" Field.named sel
  let uniq sel : ('a option, t) Selection.t = Field.obj "uniq" "ZoneHttpRequests1dGroupsUniq" Field.named sel

  let dimensions sel : ('a option, t) Selection.t =
    Field.obj "dimensions" "ZoneHttpRequests1dGroupsDimensions" Field.named sel
end

module Zone = struct
  type t = zone

  let zone_tag : (string, t) Selection.t = Field.scalar "zoneTag" "string" Field.(non_null named) Jsont.string

  let http_requests_1d ?order_by ~limit ~(filter : Http_requests_1d.filter) sel : ('a list, t) Selection.t =
    Field.obj "httpRequests1dGroups" "ZoneHttpRequests1dGroups"
      Field.(non_null (list (non_null named)))
      ~args:
        [
          Field.arg "filter" "ZoneHttpRequests1dGroupsFilter_InputObject!" Input.jsont filter;
          Field.arg "limit" "uint64!" Jsont.int limit;
          Field.opt "orderBy" "[ZoneHttpRequests1dGroupsOrderBy!]" (Jsont.list Http_requests_1d.order_by_jsont) order_by;
        ]
      sel
end

module Viewer = struct
  type t = viewer

  let budget : (int64, t) Selection.t = Field.scalar "budget" "uint64" Field.(non_null named) uint64

  let account ~account_tag sel : ('a option, t) Selection.t =
    let filter : [ `Account_filter ] Input.t = Input.make [ Input.field "accountTag" Jsont.string account_tag ] in
    Selection.map
      (function [ a ] -> Some a | _ -> None)
      (Field.obj "accounts" "account"
         Field.(non_null (list (non_null named)))
         ~args:[ Field.arg "filter" "AccountFilter_InputObject" Input.jsont filter ]
         sel)

  let zone ~zone_tag sel : ('a option, t) Selection.t =
    let filter : [ `Zone_filter ] Input.t = Input.make [ Input.field "zoneTag" Jsont.string zone_tag ] in
    Selection.map
      (function [ z ] -> Some z | _ -> None)
      (Field.obj "zones" "zone"
         Field.(non_null (list (non_null named)))
         ~args:[ Field.arg "filter" "ZoneFilter_InputObject" Input.jsont filter ]
         sel)
end

module Query = struct
  let cost : (int64, query) Selection.t = Field.scalar "cost" "uint64" Field.(non_null named) uint64
  let viewer sel : ('a option, query) Selection.t = Field.obj "viewer" "viewer" Field.named sel
end
