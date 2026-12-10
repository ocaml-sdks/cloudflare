(** The object type [ZoneHttpRequestsAdaptiveGroupsQuantiles]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_quantiles

(** 25th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p25 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p50 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p75 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p90 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p95 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p99 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile DNS Response Time (milliseconds) *)
let edge_dns_response_time_ms_p999 : (float, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Bytes returned to client *)
let edge_response_bytes_p25 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Bytes returned to client *)
let edge_response_bytes_p50 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Bytes returned to client *)
let edge_response_bytes_p75 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Bytes returned to client *)
let edge_response_bytes_p90 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Bytes returned to client *)
let edge_response_bytes_p95 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Bytes returned to client *)
let edge_response_bytes_p99 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Bytes returned to client *)
let edge_response_bytes_p999 : (float, t) Selection.t =
  Field.scalar "edgeResponseBytesP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p25 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p50 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p75 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p90 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p95 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p99 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Time To First Byte (milliseconds) *)
let edge_time_to_first_byte_ms_p999 : (float, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Origin Response Duration (milliseconds) *)
let origin_response_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "originResponseDurationMsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Origin Response Header Receive Duration (milliseconds) *)
let origin_response_header_receive_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Origin TCP Handshake Duration (milliseconds) *)
let origin_tcp_handshake_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMsP999" "float64"
    Field.(non_null named)
    Jsont.number

(** 25th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p25 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP25" "float64"
    Field.(non_null named)
    Jsont.number

(** 50th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p50 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP50" "float64"
    Field.(non_null named)
    Jsont.number

(** 75th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p75 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP75" "float64"
    Field.(non_null named)
    Jsont.number

(** 90th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p90 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP90" "float64"
    Field.(non_null named)
    Jsont.number

(** 95th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p95 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP95" "float64"
    Field.(non_null named)
    Jsont.number

(** 99th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p99 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP99" "float64"
    Field.(non_null named)
    Jsont.number

(** 99.9th percentile Origin TLS Handshake Duration (milliseconds) *)
let origin_tls_handshake_duration_ms_p999 : (float, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMsP999" "float64"
    Field.(non_null named)
    Jsont.number
