(** The object type [ZoneHttpRequestsAdaptiveGroupsAvg]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_avg

(** The proportion of requests that were inititiated by a Cloudflare Worker on
    another zone *)
let cross_zone_subrequests : (float, t) Selection.t =
  Field.scalar "crossZoneSubrequests" "float64"
    Field.(non_null named)
    Jsont.number

let edge_dns_response_time_ms : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMs" "float64"
    Field.(non_null named)
    Jsont.number

let edge_time_to_first_byte_ms : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMs" "float64"
    Field.(non_null named)
    Jsont.number

(** The average originResponseDuration, in milliseconds, excluding 0 values
    (i.e. cached ones) *)
let origin_response_duration_ms : (float, t) Selection.t =
  Field.scalar "originResponseDurationMs" "float64"
    Field.(non_null named)
    Jsont.number

(** The average originResponseHeaderReceiveDuration, in milliseconds, excluding
    0 values *)
let origin_response_header_receive_duration_ms : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMs" "float64"
    Field.(non_null named)
    Jsont.number

(** The average originTcpHandshakeDuration, in milliseconds, excluding 0 values
*)
let origin_tcp_handshake_duration_ms : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMs" "float64"
    Field.(non_null named)
    Jsont.number

(** The average originTlsHandshakeDuration, in milliseconds, excluding 0 values
*)
let origin_tls_handshake_duration_ms : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMs" "float64"
    Field.(non_null named)
    Jsont.number

let sample_interval : (float, t) Selection.t =
  Field.scalar "sampleInterval" "float64" Field.(non_null named) Jsont.number
