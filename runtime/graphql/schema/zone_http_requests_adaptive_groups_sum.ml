(** The object type [ZoneHttpRequestsAdaptiveGroupsSum]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_sum

(** Array of bot management detection ids *)
let bot_detection_id_array : (int64 list, t) Selection.t =
  Field.scalar "botDetectionIdArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Count array of bot management detection ids. Elements in this array
    correspond to elements in botDetectionIdArray by index. *)
let bot_detection_id_count_array : (int64 list, t) Selection.t =
  Field.scalar "botDetectionIdCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Bytes array of bot management detection ids. Elements in this array
    correspond to elements in botDetectionIdArray by index. *)
let bot_detection_id_response_bytes_array : (int64 list, t) Selection.t =
  Field.scalar "botDetectionIdResponseBytesArray" "uint64"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of bot management detection tags *)
let bot_detection_tag_array : (string list, t) Selection.t =
  Field.scalar "botDetectionTagArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Count array of bot management detection tags. Elements in this array
    correspond to elements in botDetectionTagArray by index. *)
let bot_detection_tag_count_array : (int64 list, t) Selection.t =
  Field.scalar "botDetectionTagCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of Accept content type category slugs (e.g. html, json, images)
    aggregated independently across requests, ordered by request count
    descending and capped at 50 entries. Each category is counted separately — a
    request accepting both text/html and application/json contributes to both
    html and json totals. *)
let client_request_accept_content_type_category_array :
    (string list, t) Selection.t =
  Field.scalar "clientRequestAcceptContentTypeCategoryArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Count array of per-category Accept content type aggregations, ordered by
    request count descending and capped at 50 entries. Elements correspond to
    clientRequestAcceptContentTypeCategoryArray by index. Each count represents
    the total number of requests that included any MIME type belonging to that
    category in their Accept header. *)
let client_request_accept_content_type_category_count_array :
    (int64 list, t) Selection.t =
  Field.scalar "clientRequestAcceptContentTypeCategoryCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** The number of requests that were inititiated by a Cloudflare Worker on
    another zone *)
let cross_zone_subrequests : (int64, t) Selection.t =
  Field.scalar "crossZoneSubrequests" "uint64" Field.(non_null named) Scalar.int

let edge_dns_response_time_ms : (int64, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMs" "uint64"
    Field.(non_null named)
    Scalar.int

let edge_request_bytes : (int64, t) Selection.t =
  Field.scalar "edgeRequestBytes" "uint64" Field.(non_null named) Scalar.int

let edge_response_bytes : (int64, t) Selection.t =
  Field.scalar "edgeResponseBytes" "uint64" Field.(non_null named) Scalar.int

let edge_time_to_first_byte_ms : (int64, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** Array of fraud detection ids *)
let fraud_detection_id_array : (int64 list, t) Selection.t =
  Field.scalar "fraudDetectionIdArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Count array of fraud detection ids. Elements in this array correspond to
    elements in fraudDetectionIdArray by index. *)
let fraud_detection_id_count_array : (int64 list, t) Selection.t =
  Field.scalar "fraudDetectionIdCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of fraud detection tags *)
let fraud_detection_tag_array : (string list, t) Selection.t =
  Field.scalar "fraudDetectionTagArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Count array of fraud detection tags. Elements in this array correspond to
    elements in fraudDetectionTagArray by index. *)
let fraud_detection_tag_count_array : (int64 list, t) Selection.t =
  Field.scalar "fraudDetectionTagCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

let origin_response_duration_ms : (int64, t) Selection.t =
  Field.scalar "originResponseDurationMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** The sum of originResponseHeaderReceiveDuration, in milliseconds *)
let origin_response_header_receive_duration_ms : (int64, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** The sum of originTcpHandshakeDuration, in milliseconds *)
let origin_tcp_handshake_duration_ms : (int64, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** The sum of originTlsHandshakeDuration, in milliseconds *)
let origin_tls_handshake_duration_ms : (int64, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** Distinct Cloudflare product IDs whose rulesets matched across aggregated
    requests *)
let product_match_product_array : (string, t) Selection.t =
  Field.scalar "productMatchProductArray" "bytes"
    Field.(non_null named)
    Jsont.string

(** Estimated request count per product ID. Elements correspond to
    productMatchProductArray by index. *)
let product_match_product_count_array : (int64 list, t) Selection.t =
  Field.scalar "productMatchProductCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Distinct ruleset UUIDs (hex-encoded) that matched across aggregated requests
*)
let product_match_ruleset_id_array : (string list, t) Selection.t =
  Field.scalar "productMatchRulesetIdArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Estimated request count per ruleset ID. Elements correspond to
    productMatchRulesetIdArray by index. *)
let product_match_ruleset_id_count_array : (int64 list, t) Selection.t =
  Field.scalar "productMatchRulesetIdCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Distinct rule metadata keys observed across aggregated requests *)
let rules_metadata_key_array : (string list, t) Selection.t =
  Field.scalar "rulesMetadataKeyArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Estimated request count per metadata key. Elements correspond to
    rulesMetadataKeyArray by index. *)
let rules_metadata_key_count_array : (int64 list, t) Selection.t =
  Field.scalar "rulesMetadataKeyCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** The number of requests by end-users that were initiated from a different
    website (i.e. where the request HTTP Referer header does not match the host
    in the HTTP Host header) *)
let visits : (int64, t) Selection.t =
  Field.scalar "visits" "uint64" Field.(non_null named) Scalar.int

(** Array of WAF request signature categories associated with the rule refs in
    wafRequestSignatureRefsArray *)
let waf_request_signature_categories_array : (string list, t) Selection.t =
  Field.scalar "wafRequestSignatureCategoriesArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Count array of WAF request signature categories. Elements in this array
    correspond to elements in wafRequestSignatureCategoriesArray by index. *)
let waf_request_signature_categories_count_array : (int64 list, t) Selection.t =
  Field.scalar "wafRequestSignatureCategoriesCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of WAF request signature refs (Ruleset field
    cf.waf.signature.request.refs) *)
let waf_request_signature_refs_array : (string list, t) Selection.t =
  Field.scalar "wafRequestSignatureRefsArray" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Count array of WAF request signature refs. Elements in this array correspond
    to elements in wafRequestSignatureRefsArray by index. *)
let waf_request_signature_refs_count_array : (int64 list, t) Selection.t =
  Field.scalar "wafRequestSignatureRefsCountArray" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int
