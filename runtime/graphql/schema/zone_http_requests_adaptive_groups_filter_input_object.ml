(** The input object [ZoneHttpRequestsAdaptiveGroupsFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] Filter.condition list ->
    t =
  Filter.make

let api_gateway_matched_endpoint :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "apiGatewayMatchedEndpoint" Jsont.string

let api_gateway_matched_host :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "apiGatewayMatchedHost" Jsont.string

let bot_detection_ids :
    ( int64,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "botDetectionIds" Scalar.int

let bot_detection_tags :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "botDetectionTags" Jsont.string

let bot_management_decision :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "botManagementDecision" Jsont.string

let bot_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "botScore" Jsont.int

let bot_score_bucket_by10 :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "botScoreBucketBy10" Jsont.int

let bot_score_src_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "botScoreSrcName" Jsont.string

let cache_reserve_used :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "cacheReserveUsed" Jsont.int

let cache_status :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "cacheStatus" Jsont.string

let client_asn_description :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientASNDescription" Jsont.string

let client_asn :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientAsn" Jsont.string

let client_asn_description_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientAsnDescription" Jsont.string

let client_country_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientCountryName" Jsont.string

let client_device_type :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientDeviceType" Jsont.string

let client_ip :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIP" Jsont.string

let client_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIp" Jsont.string

let client_referer_host :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRefererHost" Jsont.string

let client_request_accept_content_type_categories :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestAcceptContentTypeCategories" Jsont.string

let client_request_accept_content_type_names :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestAcceptContentTypeNames" Jsont.string

let client_request_accept_content_types :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestAcceptContentTypes" Jsont.string

let client_request_http_host :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPHost" Jsont.string

let client_request_http_method_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPMethodName" Jsont.string

let client_request_http_protocol :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPProtocol" Jsont.string

let client_request_http_host_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHttpHost" Jsont.string

let client_request_http_method_name_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHttpMethodName" Jsont.string

let client_request_path :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestPath" Jsont.string

let client_request_protocol :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestProtocol" Jsont.string

let client_request_query :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestQuery" Jsont.string

let client_request_query_parameter_names :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestQueryParameterNames" Jsont.string

let client_request_referer :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestReferer" Jsont.string

let client_request_scheme :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestScheme" Jsont.string

let client_ssl_protocol :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientSSLProtocol" Jsont.string

let client_ssl_protocol_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientSslProtocol" Jsont.string

let client_tls_key_exchange_group :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientTLSKeyExchangeGroup" Jsont.string

let client_tls_key_exchange_group_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "clientTlsKeyExchangeGroup" Jsont.string

let colo_code :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "coloCode" Jsont.string

let content_scan_has_failed :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanHasFailed" Jsont.int

let content_scan_num_malicious_obj :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanNumMaliciousObj" Jsont.int

let content_scan_num_obj :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanNumObj" Jsont.int

let content_scan_obj_results :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjResults" Jsont.string

let content_scan_obj_sizes :
    ( int64,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjSizes" Scalar.int

let content_scan_obj_types :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjTypes" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let edge_dns_response_time_ms :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeDnsResponseTimeMs" Jsont.int

let edge_response_content_type :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeResponseContentType" Jsont.string

let edge_response_content_type_matched :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "edgeResponseContentTypeMatched" Jsont.int

let edge_response_content_type_matched_by_wildcard :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "edgeResponseContentTypeMatchedByWildcard"
    Jsont.int

let edge_response_content_type_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeResponseContentTypeName" Jsont.string

let edge_response_status :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeResponseStatus" Jsont.int

let edge_time_to_first_byte_ms :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeTimeToFirstByteMs" Jsont.int

let edge_worker_handled :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "edgeWorkerHandled" Jsont.int

let edge_worker_status :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "edgeWorkerStatus" Jsont.int

let edge_worker_status_available :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "edgeWorkerStatusAvailable" Jsont.int

let firewall_for_ai_any_pii_category :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiAnyPiiCategory" Jsont.int

let firewall_for_ai_custom_topic_categories_scores_min :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "firewallForAiCustomTopicCategoriesScoresMin"
    Jsont.int

let firewall_for_ai_injection_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiInjectionScore" Jsont.int

let firewall_for_ai_pii_categories :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiPiiCategories" Jsont.string

let firewall_for_ai_unsafe_topic_categories :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiUnsafeTopicCategories" Jsont.string

let fraud_attack :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudAttack" Jsont.string

let fraud_detection_ids :
    ( int64,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudDetectionIds" Scalar.int

let fraud_detection_tags :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudDetectionTags" Jsont.string

let fraud_email_risk :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudEmailRisk" Jsont.string

let fraud_event_type :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudEventType" Jsont.string

let fraud_user_id :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudUserId" Jsont.string

let http_application_version :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "httpApplicationVersion" Scalar.int

let is_cross_zone_subrequest :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "isCrossZoneSubrequest" Jsont.int

let ja3_hash :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "ja3Hash" Jsont.string

let ja4 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "ja4" Jsont.string

let js_detection_passed :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "jsDetectionPassed" Jsont.string

let leaked_credential_check_result :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "leakedCredentialCheckResult" Jsont.string

let origin_asn :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originASN" Scalar.int

let origin_asn_description :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originASNDescription" Jsont.string

let origin_asn_2 :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originAsn" Scalar.int

let origin_asn_description_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originAsnDescription" Jsont.string

let origin_ip :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originIP" Jsont.string

let origin_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originIp" Jsont.string

let origin_response_duration_ms :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originResponseDurationMs" Scalar.int

let origin_response_header_receive_duration_ms :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originResponseHeaderReceiveDurationMs" Scalar.int

let origin_response_status :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originResponseStatus" Jsont.int

let origin_tcp_handshake_duration_ms :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originTcpHandshakeDurationMs" Jsont.int

let origin_tls_handshake_duration_ms :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originTlsHandshakeDurationMs" Jsont.int

let origin_tls_key_exchange_group :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "originTlsKeyExchangeGroup" Jsont.string

let pay_per_crawl_status :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "payPerCrawlStatus" Jsont.string

let ray_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "rayName" Jsont.string

let request_source :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "requestSource" Jsont.string

let sample_interval :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sampleInterval" Scalar.int

let schema_validation_learned_outcome :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "schemaValidationLearnedOutcome" Jsont.string

let schema_validation_uploaded_outcome :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "schemaValidationUploadedOutcome" Jsont.string

let security_action :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "securityAction" Jsont.string

let security_source :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "securitySource" Jsont.string

let session_id_hash :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "sessionIdHash" Jsont.string

let threat_intel_ip_datasets :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "threatIntelIpDatasets" Jsont.string

let threat_intel_ip_event_ids :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "threatIntelIpEventIds" Jsont.string

let upper_tier_colo_name :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "upperTierColoName" Jsont.string

let user_agent :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "userAgent" Jsont.string

let user_agent_browser :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "userAgentBrowser" Jsont.string

let user_agent_os :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "userAgentOS" Jsont.string

let user_agent_os_2 :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "userAgentOs" Jsont.string

let verified_bot_category :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "verifiedBotCategory" Jsont.string

let waf_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafAttackScore" Jsont.int

let waf_attack_score_class :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "wafAttackScoreClass" Jsont.string

let waf_path_traversal_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafPathTraversalAttackScore" Jsont.int

let waf_rce_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafRceAttackScore" Jsont.int

let waf_request_signature_categories :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "wafRequestSignatureCategories" Jsont.string

let waf_request_signature_refs :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "wafRequestSignatureRefs" Jsont.string

let waf_sqli_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafSqliAttackScore" Jsont.int

let waf_xss_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafXssAttackScore" Jsont.int

let web_assets_labels_managed :
    ( string,
      Filter.array,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "webAssetsLabelsManaged" Jsont.string

let web_assets_operation_id :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "webAssetsOperationId" Jsont.string

let x_requested_with :
    ( string,
      Filter.text,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "xRequestedWith" Jsont.string

let zone_version :
    ( int64,
      Filter.ordered,
      [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] )
    Filter.column =
  Filter.column "zoneVersion" Scalar.int
