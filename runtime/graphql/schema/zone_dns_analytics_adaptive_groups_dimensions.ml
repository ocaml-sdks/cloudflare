(** The object type [ZoneDnsAnalyticsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_dns_analytics_adaptive_groups_dimensions

(** IATA airport code of the data center that processed the query *)
let colo_name : (string, t) Selection.t =
  Field.scalar "coloName" "string" Field.(non_null named) Jsont.string

(** Date on which the query was received *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** Time at which the query was received *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** Time at which the query was received, truncated to multiple of 15 minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Time at which the query was received, truncated to multiple of 5 minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Time at which the query was received, truncated to multiple of 30 minutes *)
let datetime_half_of_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHalfOfHour" "Time"
    Field.(non_null named)
    Scalar.date_time

(** Time at which the query was received, truncated to the hour *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** Time at which the query was received, truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

include (
  struct
    let destination_ip : (string, t) Selection.t =
      Field.scalar "destinationIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val destination_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use destinationIp instead."]
      (** Cloudflare edge IP address that the query was received at *)
    end)

(** Cloudflare edge IP address that the query was received at *)
let destination_ip_2 : (string, t) Selection.t =
  Field.scalar "destinationIp" "string" Field.(non_null named) Jsont.string

(** Internet Protocol version over which the query was received *)
let ip_version : (int, t) Selection.t =
  Field.scalar "ipVersion" "uint8" Field.(non_null named) Jsont.int

(** Transport protocol over which the query was received *)
let protocol : (string, t) Selection.t =
  Field.scalar "protocol" "string" Field.(non_null named) Jsont.string

(** DNS query name without trailing dot *)
let query_name : (string, t) Selection.t =
  Field.scalar "queryName" "string" Field.(non_null named) Jsont.string

(** Size of the DNS query in bytes (in multiples of 16) *)
let query_size_bucket : (string, t) Selection.t =
  Field.scalar "querySizeBucket" "string" Field.(non_null named) Jsont.string

(** DNS query type *)
let query_type : (string, t) Selection.t =
  Field.scalar "queryType" "string" Field.(non_null named) Jsont.string

(** Whether the DNS response was served from cache *)
let response_cached : (int, t) Selection.t =
  Field.scalar "responseCached" "uint8" Field.(non_null named) Jsont.int

(** DNS response code *)
let response_code : (string, t) Selection.t =
  Field.scalar "responseCode" "string" Field.(non_null named) Jsont.string

(** Size of the DNS response in bytes (in multiples of 16) *)
let response_size_bucket : (string, t) Selection.t =
  Field.scalar "responseSizeBucket" "string" Field.(non_null named) Jsont.string

(** Whether a stale DNS response was served from cache *)
let response_stale : (int, t) Selection.t =
  Field.scalar "responseStale" "uint8" Field.(non_null named) Jsont.int

include (
  struct
    let source_ip : (string, t) Selection.t =
      Field.scalar "sourceIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val source_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use sourceIp instead."]
      (** IP address of the client that sent the query (usually this is the
          resolver's IP address) *)
    end)

(** IP address of the client that sent the query (usually this is the resolver's
    IP address) *)
let source_ip_2 : (string, t) Selection.t =
  Field.scalar "sourceIp" "string" Field.(non_null named) Jsont.string

include (
  struct
    let upstream_ip : (string, t) Selection.t =
      Field.scalar "upstreamIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val upstream_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use upstreamIp instead."]
      (** Upstream server that the query was forwarded to *)
    end)

(** Upstream server that the query was forwarded to *)
let upstream_ip_2 : (string, t) Selection.t =
  Field.scalar "upstreamIp" "string" Field.(non_null named) Jsont.string
