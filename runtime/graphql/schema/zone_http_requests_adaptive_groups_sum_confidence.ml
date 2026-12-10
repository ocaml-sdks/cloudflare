(** The object type [ZoneHttpRequestsAdaptiveGroupsSumConfidence]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_sum_confidence

(** Confidence interval for the corresponding point estimate *)
let cross_zone_subrequests (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "crossZoneSubrequests" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let edge_dns_response_time_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "edgeDnsResponseTimeMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let edge_request_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "edgeRequestBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let edge_response_bytes (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "edgeResponseBytes" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let edge_time_to_first_byte_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "edgeTimeToFirstByteMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let origin_response_duration_ms (sel : ('a, Types.confidence) Selection.t) :
    ('a, t) Selection.t =
  Field.obj "originResponseDurationMs" "Confidence" Field.(non_null named) sel

(** Confidence interval for the corresponding point estimate *)
let origin_response_header_receive_duration_ms
    (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "originResponseHeaderReceiveDurationMs" "Confidence"
    Field.(non_null named)
    sel

(** Confidence interval for the corresponding point estimate *)
let origin_tcp_handshake_duration_ms (sel : ('a, Types.confidence) Selection.t)
    : ('a, t) Selection.t =
  Field.obj "originTcpHandshakeDurationMs" "Confidence"
    Field.(non_null named)
    sel

(** Confidence interval for the corresponding point estimate *)
let origin_tls_handshake_duration_ms (sel : ('a, Types.confidence) Selection.t)
    : ('a, t) Selection.t =
  Field.obj "originTlsHandshakeDurationMs" "Confidence"
    Field.(non_null named)
    sel

(** Confidence interval for the corresponding point estimate *)
let visits (sel : ('a, Types.confidence) Selection.t) : ('a, t) Selection.t =
  Field.obj "visits" "Confidence" Field.(non_null named) sel
