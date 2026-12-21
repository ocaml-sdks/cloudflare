(** The object type [ZoneHttpRequestsAdaptiveGroupsDimensions]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_dimensions

(** API Gateway (Web Assets) endpoint matched at the edge *)
let api_gateway_matched_endpoint : (string, t) Selection.t =
  Field.scalar "apiGatewayMatchedEndpoint" "string"
    Field.(non_null named)
    Jsont.string

(** API Gateway (Web Assets) host matched at the edge *)
let api_gateway_matched_host : (string, t) Selection.t =
  Field.scalar "apiGatewayMatchedHost" "string"
    Field.(non_null named)
    Jsont.string

(** Array of detections ids that matched this request *)
let bot_detection_ids : (int64 list, t) Selection.t =
  Field.scalar "botDetectionIds" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of detections tags that matched this request *)
let bot_detection_tags : (string list, t) Selection.t =
  Field.scalar "botDetectionTags" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Judgement of the bot management system *)
let bot_management_decision : (string, t) Selection.t =
  Field.scalar "botManagementDecision" "string"
    Field.(non_null named)
    Jsont.string

(** The final score originated from bot management detections. *)
let bot_score : (int, t) Selection.t =
  Field.scalar "botScore" "uint8" Field.(non_null named) Jsont.int

(** Range of the bot management score *)
let bot_score_bucket_by10 : (int, t) Selection.t =
  Field.scalar "botScoreBucketBy10" "uint8" Field.(non_null named) Jsont.int

(** Name of the source detection which generated the bot management score. *)
let bot_score_src_name : (string, t) Selection.t =
  Field.scalar "botScoreSrcName" "string" Field.(non_null named) Jsont.string

(** Used Cache Reserve to serve the response *)
let cache_reserve_used : (int, t) Selection.t =
  Field.scalar "cacheReserveUsed" "uint8" Field.(non_null named) Jsont.int

let cache_status : (string, t) Selection.t =
  Field.scalar "cacheStatus" "string" Field.(non_null named) Jsont.string

include (
  struct
    let client_asn_description : (string, t) Selection.t =
      Field.scalar "clientASNDescription" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_asn_description : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientAsnDescription instead."]
      (** The ASN of the visitor as string *)
    end)

let client_asn : (string, t) Selection.t =
  Field.scalar "clientAsn" "string" Field.(non_null named) Jsont.string

(** The ASN of the visitor as string *)
let client_asn_description_2 : (string, t) Selection.t =
  Field.scalar "clientAsnDescription" "string"
    Field.(non_null named)
    Jsont.string

(** Country from which request originated *)
let client_country_name : (string, t) Selection.t =
  Field.scalar "clientCountryName" "string" Field.(non_null named) Jsont.string

let client_device_type : (string, t) Selection.t =
  Field.scalar "clientDeviceType" "string" Field.(non_null named) Jsont.string

include (
  struct
    let client_ip : (string, t) Selection.t =
      Field.scalar "clientIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val client_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use clientIp instead."]
    end)

let client_ip_2 : (string, t) Selection.t =
  Field.scalar "clientIp" "string" Field.(non_null named) Jsont.string

(** The referrer host *)
let client_referer_host : (string, t) Selection.t =
  Field.scalar "clientRefererHost" "string" Field.(non_null named) Jsont.string

(** List of high-level content type categories (e.g. html, json, images,
    javascript) accepted by the client, grouped from the Accept request header's
    MIME types. *)
let client_request_accept_content_type_categories : (string list, t) Selection.t
    =
  Field.scalar "clientRequestAcceptContentTypeCategories" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** High-level content type category (e.g. html, json, images, javascript)
    accepted by the client, grouped from the Accept request header's MIME types.
    A request that accepts multiple categories is counted under each. *)
let client_request_accept_content_type_category : (string, t) Selection.t =
  Field.scalar "clientRequestAcceptContentTypeCategory" "string"
    Field.(non_null named)
    Jsont.string

(** List of MIME content type extension names accepted by the client (including
    wildcards) *)
let client_request_accept_content_type_names : (string list, t) Selection.t =
  Field.scalar "clientRequestAcceptContentTypeNames" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** List of MIME content types accepted by the client (including wildcards) *)
let client_request_accept_content_types : (string list, t) Selection.t =
  Field.scalar "clientRequestAcceptContentTypes" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

include (
  struct
    let client_request_http_host : (string, t) Selection.t =
      Field.scalar "clientRequestHTTPHost" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_request_http_host : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientRequestHttpHost instead."]
      (** Host requested by the client *)
    end)

include (
  struct
    let client_request_http_method_name : (string, t) Selection.t =
      Field.scalar "clientRequestHTTPMethodName" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_request_http_method_name : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientRequestHttpMethodName instead."]
      (** HTTP method of client request *)
    end)

include (
  struct
    let client_request_http_protocol : (string, t) Selection.t =
      Field.scalar "clientRequestHTTPProtocol" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_request_http_protocol : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientRequestProtocol instead."]
      (** HTTP protocol version *)
    end)

(** Host requested by the client *)
let client_request_http_host_2 : (string, t) Selection.t =
  Field.scalar "clientRequestHttpHost" "string"
    Field.(non_null named)
    Jsont.string

(** HTTP method of client request *)
let client_request_http_method_name_2 : (string, t) Selection.t =
  Field.scalar "clientRequestHttpMethodName" "string"
    Field.(non_null named)
    Jsont.string

(** Path of client request *)
let client_request_path : (string, t) Selection.t =
  Field.scalar "clientRequestPath" "string" Field.(non_null named) Jsont.string

(** HTTP protocol version *)
let client_request_protocol : (string, t) Selection.t =
  Field.scalar "clientRequestProtocol" "string"
    Field.(non_null named)
    Jsont.string

(** Query parameters of client request *)
let client_request_query : (string, t) Selection.t =
  Field.scalar "clientRequestQuery" "string" Field.(non_null named) Jsont.string

(** Beta. Query parameter names of client request *)
let client_request_query_parameter_names : (string list, t) Selection.t =
  Field.scalar "clientRequestQueryParameterNames" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** HTTP request referrer *)
let client_request_referer : (string, t) Selection.t =
  Field.scalar "clientRequestReferer" "string"
    Field.(non_null named)
    Jsont.string

(** HTTP request URI scheme (http/https) *)
let client_request_scheme : (string, t) Selection.t =
  Field.scalar "clientRequestScheme" "string"
    Field.(non_null named)
    Jsont.string

include (
  struct
    let client_ssl_protocol : (string, t) Selection.t =
      Field.scalar "clientSSLProtocol" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_ssl_protocol : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use clientSslProtocol instead."]
      (** SSL protocol version *)
    end)

(** SSL protocol version *)
let client_ssl_protocol_2 : (string, t) Selection.t =
  Field.scalar "clientSslProtocol" "string" Field.(non_null named) Jsont.string

include (
  struct
    let client_tls_key_exchange_group : (string, t) Selection.t =
      Field.scalar "clientTLSKeyExchangeGroup" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_tls_key_exchange_group : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientTlsKeyExchangeGroup instead."]
      (** TLS key exchange group negotiated between the client and Cloudflare *)
    end)

(** TLS key exchange group negotiated between the client and Cloudflare *)
let client_tls_key_exchange_group_2 : (string, t) Selection.t =
  Field.scalar "clientTlsKeyExchangeGroup" "string"
    Field.(non_null named)
    Jsont.string

let colo_code : (string, t) Selection.t =
  Field.scalar "coloCode" "string" Field.(non_null named) Jsont.string

(** 1 if not all contents for this request where successfully scanned, else 0 *)
let content_scan_has_failed : (int, t) Selection.t =
  Field.scalar "contentScanHasFailed" "uint8" Field.(non_null named) Jsont.int

(** Number of scannable content objects that are malicious *)
let content_scan_num_malicious_obj : (int, t) Selection.t =
  Field.scalar "contentScanNumMaliciousObj" "uint8"
    Field.(non_null named)
    Jsont.int

(** Number of scannable content objects *)
let content_scan_num_obj : (int, t) Selection.t =
  Field.scalar "contentScanNumObj" "uint8" Field.(non_null named) Jsont.int

(** Array of scan results in order of detection *)
let content_scan_obj_results : (string list, t) Selection.t =
  Field.scalar "contentScanObjResults" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Array of scan sizes in order of detection *)
let content_scan_obj_sizes : (int64 list, t) Selection.t =
  Field.scalar "contentScanObjSizes" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of content types in order of detection *)
let content_scan_obj_types : (string list, t) Selection.t =
  Field.scalar "contentScanObjTypes" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** The date the event occurred at the edge *)
let date : (Ptime.date, t) Selection.t =
  Field.scalar "date" "Date" Field.(non_null named) Scalar.date

(** The date and time the event occurred at the edge *)
let datetime : (Ptime.t, t) Selection.t =
  Field.scalar "datetime" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the event occurred at the edge truncated to a multiple of
    15 minutes *)
let datetime_fifteen_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFifteenMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the event occurred at the edge truncated to a multiple of
    5 minutes *)
let datetime_five_minutes : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeFiveMinutes" "Time"
    Field.(non_null named)
    Scalar.date_time

(** The date and time the event occurred at the edge truncated to hours *)
let datetime_hour : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeHour" "Time" Field.(non_null named) Scalar.date_time

(** The date and time the event occurred at the edge truncated to the minute *)
let datetime_minute : (Ptime.t, t) Selection.t =
  Field.scalar "datetimeMinute" "Time" Field.(non_null named) Scalar.date_time

(** The time elapsed resolving a CNAME if it was required to reach your origin
*)
let edge_dns_response_time_ms : (int, t) Selection.t =
  Field.scalar "edgeDnsResponseTimeMs" "uint16" Field.(non_null named) Jsont.int

(** MIME type of the response *)
let edge_response_content_type : (string, t) Selection.t =
  Field.scalar "edgeResponseContentType" "string"
    Field.(non_null named)
    Jsont.string

(** 1 if the MIME type of the response is one of the MIME content types accepted
    by the client (including wildcards), 0 otherwise *)
let edge_response_content_type_matched : (int, t) Selection.t =
  Field.scalar "edgeResponseContentTypeMatched" "uint8"
    Field.(non_null named)
    Jsont.int

(** 1 if the MIME type of the response matched only via a wildcard in the
    content types accepted by the client (not an exact match), 0 otherwise *)
let edge_response_content_type_matched_by_wildcard : (int, t) Selection.t =
  Field.scalar "edgeResponseContentTypeMatchedByWildcard" "uint8"
    Field.(non_null named)
    Jsont.int

let edge_response_content_type_name : (string, t) Selection.t =
  Field.scalar "edgeResponseContentTypeName" "string"
    Field.(non_null named)
    Jsont.string

let edge_response_status : (int, t) Selection.t =
  Field.scalar "edgeResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** The time elapsed between processing the first byte of the request until when
    we started sending a response *)
let edge_time_to_first_byte_ms : (int, t) Selection.t =
  Field.scalar "edgeTimeToFirstByteMs" "uint16" Field.(non_null named) Jsont.int

(** Whether firewallForAiPiiCategories is non empty. 0 if empty, 1 if not empty.
*)
let firewall_for_ai_any_pii_category : (int, t) Selection.t =
  Field.scalar "firewallForAiAnyPiiCategory" "int8"
    Field.(non_null named)
    Jsont.int

(** Minimum score across all the defined firewall for ai custom topics; 100 if
    empty. *)
let firewall_for_ai_custom_topic_categories_scores_min : (int, t) Selection.t =
  Field.scalar "firewallForAiCustomTopicCategoriesScoresMin" "uint8"
    Field.(non_null named)
    Jsont.int

(** Corresponds to the Ruleset field cf.llm.prompt.injection_score. *)
let firewall_for_ai_injection_score : (int, t) Selection.t =
  Field.scalar "firewallForAiInjectionScore" "int8"
    Field.(non_null named)
    Jsont.int

(** Corresponds to the Ruleset field cf.llm.prompt.pii_categories. *)
let firewall_for_ai_pii_categories : (string list, t) Selection.t =
  Field.scalar "firewallForAiPiiCategories" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Corresponds to the Ruleset field cf.llm.prompt.unsafe_data_categories. *)
let firewall_for_ai_unsafe_topic_categories : (string list, t) Selection.t =
  Field.scalar "firewallForAiUnsafeTopicCategories" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** The primary attack or use case detected in the request by Fraud detections
*)
let fraud_attack : (string, t) Selection.t =
  Field.scalar "fraudAttack" "string" Field.(non_null named) Jsont.string

(** Array of fraud detections ids that matched this request *)
let fraud_detection_ids : (int64 list, t) Selection.t =
  Field.scalar "fraudDetectionIds" "uint32"
    Field.(non_null (list (non_null named)))
    Scalar.int

(** Array of fraud detections tags that matched this request *)
let fraud_detection_tags : (string list, t) Selection.t =
  Field.scalar "fraudDetectionTags" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Risk of a specific email address in account signup attempts *)
let fraud_email_risk : (string, t) Selection.t =
  Field.scalar "fraudEmailRisk" "string" Field.(non_null named) Jsont.string

(** Identifies action that a given user is performing. Possible values are
    login, signup. *)
let fraud_event_type : (string, t) Selection.t =
  Field.scalar "fraudEventType" "string" Field.(non_null named) Jsont.string

(** A unique identifier generated by the Fraud Detection system for each user,
    generated during any action determined by the fraud event type. *)
let fraud_user_id : (string, t) Selection.t =
  Field.scalar "fraudUserId" "string" Field.(non_null named) Jsont.string

include (
  struct
    let http_application_version : (int64, t) Selection.t =
      Field.scalar "httpApplicationVersion" "uint64"
        Field.(non_null named)
        Scalar.int
  end :
    sig
      val http_application_version : (int64, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use zoneVersion instead."]
      (** The version of a zone *)
    end)

(** '1' if a request was inititiated by a Cloudflare Worker on another zone; '0'
    otherwise. *)
let is_cross_zone_subrequest : (int, t) Selection.t =
  Field.scalar "isCrossZoneSubrequest" "uint8" Field.(non_null named) Jsont.int

(** MD5 hash of the JA3 TLS fingerprint *)
let ja3_hash : (string, t) Selection.t =
  Field.scalar "ja3Hash" "string" Field.(non_null named) Jsont.string

(** JA4 TLS fingerprint *)
let ja4 : (string, t) Selection.t =
  Field.scalar "ja4" "string" Field.(non_null named) Jsont.string

(** Whether the request passed background JavaScript Detection *)
let js_detection_passed : (string, t) Selection.t =
  Field.scalar "jsDetectionPassed" "string" Field.(non_null named) Jsont.string

(** The distinct result of checking for leaked credentials *)
let leaked_credential_check_result : (string, t) Selection.t =
  Field.scalar "leakedCredentialCheckResult" "string"
    Field.(non_null named)
    Jsont.string

include (
  struct
    let origin_asn : (int64, t) Selection.t =
      Field.scalar "originASN" "uint32" Field.(non_null named) Scalar.int
  end :
    sig
      val origin_asn : (int64, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use originAsn instead."]
    end)

include (
  struct
    let origin_asn_description : (string, t) Selection.t =
      Field.scalar "originASNDescription" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val origin_asn_description : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use originAsnDescription instead."]
      (** ASN associated with origin *)
    end)

let origin_asn_2 : (int64, t) Selection.t =
  Field.scalar "originAsn" "uint32" Field.(non_null named) Scalar.int

(** ASN associated with origin *)
let origin_asn_description_2 : (string, t) Selection.t =
  Field.scalar "originAsnDescription" "string"
    Field.(non_null named)
    Jsont.string

include (
  struct
    let origin_ip : (string, t) Selection.t =
      Field.scalar "originIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val origin_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use originIp instead."]
    end)

let origin_ip_2 : (string, t) Selection.t =
  Field.scalar "originIp" "string" Field.(non_null named) Jsont.string

let origin_response_duration_ms : (int64, t) Selection.t =
  Field.scalar "originResponseDurationMs" "uint64"
    Field.(non_null named)
    Scalar.int

(** The time elapsed between completing the TLS handshake and receiving the
    origin response headers *)
let origin_response_header_receive_duration_ms : (int64, t) Selection.t =
  Field.scalar "originResponseHeaderReceiveDurationMs" "uint32"
    Field.(non_null named)
    Scalar.int

(** HTTP response status code returned by the origin. Note: this may be 0 if
    requests are fronted by a worker. *)
let origin_response_status : (int, t) Selection.t =
  Field.scalar "originResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** The time elapsed between the start and completion of the TCP handshake with
    the origin *)
let origin_tcp_handshake_duration_ms : (int, t) Selection.t =
  Field.scalar "originTcpHandshakeDurationMs" "uint16"
    Field.(non_null named)
    Jsont.int

(** The time elapsed between the start and completion of the TLS handshake with
    the origin *)
let origin_tls_handshake_duration_ms : (int, t) Selection.t =
  Field.scalar "originTlsHandshakeDurationMs" "uint16"
    Field.(non_null named)
    Jsont.int

(** TLS key exchange group negotiated between Cloudflare and the origin (for
    example, 'X25519MLKEM768'). 'UNK' means that the group could not be
    determined or that Cloudflare did not connect to the origin (for example, a
    cache hit). 'NONE' means that RSA key exchange was used or that TLS was not
    used. *)
let origin_tls_key_exchange_group : (string, t) Selection.t =
  Field.scalar "originTlsKeyExchangeGroup" "string"
    Field.(non_null named)
    Jsont.string

(** Pay Per Crawl outcome, when applicable (e.g. request enabled for charging
    and not blocked by a WAF rule) *)
let pay_per_crawl_status : (string, t) Selection.t =
  Field.scalar "payPerCrawlStatus" "string" Field.(non_null named) Jsont.string

let request_source : (string, t) Selection.t =
  Field.scalar "requestSource" "string" Field.(non_null named) Jsont.string

(** ABR sample interval *)
let sample_interval : (int64, t) Selection.t =
  Field.scalar "sampleInterval" "uint32" Field.(non_null named) Scalar.int

(** The outcome of running API Shield Managed Schema Validation for this request
    against the Cloudflare-learned schema (e.g. valid or violated; empty when
    managed schema validation did not run for the request) *)
let schema_validation_learned_outcome : (string, t) Selection.t =
  Field.scalar "schemaValidationLearnedOutcome" "string"
    Field.(non_null named)
    Jsont.string

(** The outcome of running API Shield Schema Validation for this request against
    the customer-uploaded schema (e.g. valid or violated; empty when schema
    validation did not run for the request) *)
let schema_validation_uploaded_outcome : (string, t) Selection.t =
  Field.scalar "schemaValidationUploadedOutcome" "string"
    Field.(non_null named)
    Jsont.string

(** The code of the first-class action the Cloudflare Firewall took on this
    request *)
let security_action : (string, t) Selection.t =
  Field.scalar "securityAction" "string" Field.(non_null named) Jsont.string

(** The Cloudflare security product triggered by this request *)
let security_source : (string, t) Selection.t =
  Field.scalar "securitySource" "string" Field.(non_null named) Jsont.string

(** API Security Session ID hash *)
let session_id_hash : (string, t) Selection.t =
  Field.scalar "sessionIdHash" "string" Field.(non_null named) Jsont.string

(** Threat Intelligence dataset(s) that matched the visitor IP address (e.g.
    ddos, waf) *)
let threat_intel_ip_datasets : (string list, t) Selection.t =
  Field.scalar "threatIntelIpDatasets" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** UUIDv4 identifiers linking to Threat Intelligence events that matched the
    visitor IP address *)
let threat_intel_ip_event_ids : (string list, t) Selection.t =
  Field.scalar "threatIntelIpEventIds" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Upper tier data center; empty when no upper tier was used *)
let upper_tier_colo_name : (string, t) Selection.t =
  Field.scalar "upperTierColoName" "string" Field.(non_null named) Jsont.string

let user_agent : (string, t) Selection.t =
  Field.scalar "userAgent" "string" Field.(non_null named) Jsont.string

(** Browser parsed from the user agent *)
let user_agent_browser : (string, t) Selection.t =
  Field.scalar "userAgentBrowser" "string" Field.(non_null named) Jsont.string

include (
  struct
    let user_agent_os : (string, t) Selection.t =
      Field.scalar "userAgentOS" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val user_agent_os : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use userAgentOs instead."]
      (** OS parsed from the user agent *)
    end)

(** OS parsed from the user agent *)
let user_agent_os_2 : (string, t) Selection.t =
  Field.scalar "userAgentOs" "string" Field.(non_null named) Jsont.string

(** The category of verified bot *)
let verified_bot_category : (string, t) Selection.t =
  Field.scalar "verifiedBotCategory" "string"
    Field.(non_null named)
    Jsont.string

(** Beta. Overall request score generated by the WAF detection module *)
let waf_attack_score : (int, t) Selection.t =
  Field.scalar "wafAttackScore" "uint8" Field.(non_null named) Jsont.int

(** Beta. Overall request score class generated by the WAF detection module *)
let waf_attack_score_class : (string, t) Selection.t =
  Field.scalar "wafAttackScoreClass" "string"
    Field.(non_null named)
    Jsont.string

(** Beta. WAF score for a Path Traversal attack *)
let waf_path_traversal_attack_score : (int, t) Selection.t =
  Field.scalar "wafPathTraversalAttackScore" "uint8"
    Field.(non_null named)
    Jsont.int

(** Beta. WAF score for a RCE attack *)
let waf_rce_attack_score : (int, t) Selection.t =
  Field.scalar "wafRceAttackScore" "uint8" Field.(non_null named) Jsont.int

(** 1-D array of the categories associated with the rules ref in
    wafRequestSignatureRefs *)
let waf_request_signature_categories : (string list, t) Selection.t =
  Field.scalar "wafRequestSignatureCategories" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** cf.waf.signature.request.refs Ruleset field truncated to maximum 10
    elements. *)
let waf_request_signature_refs : (string list, t) Selection.t =
  Field.scalar "wafRequestSignatureRefs" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Beta. WAF score for a SQLi attack *)
let waf_sqli_attack_score : (int, t) Selection.t =
  Field.scalar "wafSqliAttackScore" "uint8" Field.(non_null named) Jsont.int

(** Beta. WAF score for a XSS attack *)
let waf_xss_attack_score : (int, t) Selection.t =
  Field.scalar "wafXssAttackScore" "uint8" Field.(non_null named) Jsont.int

(** Managed Web Asset Labels (Cloudflare-defined labels, e.g. cf-log-in, cf-llm)
*)
let web_assets_labels_managed : (string list, t) Selection.t =
  Field.scalar "webAssetsLabelsManaged" "string"
    Field.(non_null (list (non_null named)))
    Jsont.string

(** Web Asset Operation ID *)
let web_assets_operation_id : (string, t) Selection.t =
  Field.scalar "webAssetsOperationId" "string"
    Field.(non_null named)
    Jsont.string

(** The X-Requested-With header of the client request *)
let x_requested_with : (string, t) Selection.t =
  Field.scalar "xRequestedWith" "string" Field.(non_null named) Jsont.string

(** The version of a zone *)
let zone_version : (int64, t) Selection.t =
  Field.scalar "zoneVersion" "uint64" Field.(non_null named) Scalar.int
