(** The enum [ZoneHttpRequestsAdaptiveGroupsOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_http_requests_adaptive_groups_order_by

let api_gateway_matched_endpoint :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "apiGatewayMatchedEndpoint"

let api_gateway_matched_host :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "apiGatewayMatchedHost"

let avg_cross_zone_subrequests :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_crossZoneSubrequests"

let avg_edge_dns_response_time_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_edgeDnsResponseTimeMs"

let avg_edge_time_to_first_byte_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_edgeTimeToFirstByteMs"

let avg_origin_response_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_originResponseDurationMs"

let avg_origin_response_header_receive_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_originResponseHeaderReceiveDurationMs"

let avg_origin_tcp_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_originTcpHandshakeDurationMs"

let avg_origin_tls_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_originTlsHandshakeDurationMs"

let avg_sample_interval :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "avg_sampleInterval"

let bot_detection_ids : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "botDetectionIds"

let bot_detection_tags : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "botDetectionTags"

let bot_management_decision :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "botManagementDecision"

let bot_score_bucket_by10 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "botScoreBucketBy10"

let bot_score_src_name : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "botScoreSrcName"

let bot_score : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "botScore"

let cache_reserve_used : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "cacheReserveUsed"

let cache_status : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "cacheStatus"

let client_asn_description :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientASNDescription"

let client_asn_description_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientAsnDescription"

let client_asn : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientAsn"

let client_country_name :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientCountryName"

let client_device_type : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "clientDeviceType"

let client_ip : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientIP"

let client_ip_2 : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientIp"

let client_referer_host :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRefererHost"

let client_request_accept_content_type_categories :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestAcceptContentTypeCategories"

let client_request_accept_content_type_names :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestAcceptContentTypeNames"

let client_request_accept_content_types :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestAcceptContentTypes"

let client_request_http_host :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestHTTPHost"

let client_request_http_method_name :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestHTTPMethodName"

let client_request_http_protocol :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestHTTPProtocol"

let client_request_http_host_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestHttpHost"

let client_request_http_method_name_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestHttpMethodName"

let client_request_path :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestPath"

let client_request_protocol :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestProtocol"

let client_request_query_parameter_names :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestQueryParameterNames"

let client_request_query :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestQuery"

let client_request_referer :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestReferer"

let client_request_scheme :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientRequestScheme"

let client_ssl_protocol :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientSSLProtocol"

let client_ssl_protocol_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientSslProtocol"

let client_tls_key_exchange_group :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientTLSKeyExchangeGroup"

let client_tls_key_exchange_group_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "clientTlsKeyExchangeGroup"

let colo_code : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "coloCode"

let content_scan_has_failed :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanHasFailed"

let content_scan_num_malicious_obj :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanNumMaliciousObj"

let content_scan_num_obj :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanNumObj"

let content_scan_obj_results :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanObjResults"

let content_scan_obj_sizes :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanObjSizes"

let content_scan_obj_types :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "contentScanObjTypes"

let count : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "count"

let date : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "datetime"

let edge_dns_response_time_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeDnsResponseTimeMs"

let edge_response_content_type_matched_by_wildcard :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseContentTypeMatchedByWildcard"

let edge_response_content_type_matched :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseContentTypeMatched"

let edge_response_content_type_name :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseContentTypeName"

let edge_response_content_type :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseContentType"

let edge_response_status :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeResponseStatus"

let edge_time_to_first_byte_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "edgeTimeToFirstByteMs"

let firewall_for_ai_any_pii_category :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "firewallForAiAnyPiiCategory"

let firewall_for_ai_custom_topic_categories_scores_min :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "firewallForAiCustomTopicCategoriesScoresMin"

let firewall_for_ai_injection_score :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "firewallForAiInjectionScore"

let firewall_for_ai_pii_categories :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "firewallForAiPiiCategories"

let firewall_for_ai_unsafe_topic_categories :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "firewallForAiUnsafeTopicCategories"

let fraud_attack : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudAttack"

let fraud_detection_ids :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudDetectionIds"

let fraud_detection_tags :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudDetectionTags"

let fraud_email_risk : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudEmailRisk"

let fraud_event_type : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudEventType"

let fraud_user_id : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "fraudUserId"

let http_application_version :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "httpApplicationVersion"

let is_cross_zone_subrequest :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isCrossZoneSubrequest"

let is_speed_brain_prefetch :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "isSpeedBrainPrefetch"

let ja3_hash : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ja3Hash"

let ja4 : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ja4"

let js_detection_passed :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "jsDetectionPassed"

let leaked_credential_check_result :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "leakedCredentialCheckResult"

let origin_asn_description :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originASNDescription"

let origin_asn : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originASN"

let origin_asn_description_2 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originAsnDescription"

let origin_asn_2 : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originAsn"

let origin_ip : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originIP"

let origin_ip_2 : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originIp"

let origin_response_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originResponseDurationMs"

let origin_response_header_receive_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originResponseHeaderReceiveDurationMs"

let origin_response_status :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originResponseStatus"

let origin_tcp_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originTcpHandshakeDurationMs"

let origin_tls_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originTlsHandshakeDurationMs"

let origin_tls_key_exchange_group :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "originTlsKeyExchangeGroup"

let pay_per_crawl_status :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "payPerCrawlStatus"

let quantiles_edge_dns_response_time_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP25"

let quantiles_edge_dns_response_time_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP50"

let quantiles_edge_dns_response_time_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP75"

let quantiles_edge_dns_response_time_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP90"

let quantiles_edge_dns_response_time_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP95"

let quantiles_edge_dns_response_time_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP999"

let quantiles_edge_dns_response_time_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeDnsResponseTimeMsP99"

let quantiles_edge_response_bytes_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP25"

let quantiles_edge_response_bytes_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP50"

let quantiles_edge_response_bytes_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP75"

let quantiles_edge_response_bytes_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP90"

let quantiles_edge_response_bytes_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP95"

let quantiles_edge_response_bytes_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP999"

let quantiles_edge_response_bytes_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeResponseBytesP99"

let quantiles_edge_time_to_first_byte_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP25"

let quantiles_edge_time_to_first_byte_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP50"

let quantiles_edge_time_to_first_byte_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP75"

let quantiles_edge_time_to_first_byte_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP90"

let quantiles_edge_time_to_first_byte_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP95"

let quantiles_edge_time_to_first_byte_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP999"

let quantiles_edge_time_to_first_byte_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_edgeTimeToFirstByteMsP99"

let quantiles_origin_response_duration_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP25"

let quantiles_origin_response_duration_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP50"

let quantiles_origin_response_duration_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP75"

let quantiles_origin_response_duration_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP90"

let quantiles_origin_response_duration_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP95"

let quantiles_origin_response_duration_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP999"

let quantiles_origin_response_duration_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseDurationMsP99"

let quantiles_origin_response_header_receive_duration_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP25"

let quantiles_origin_response_header_receive_duration_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP50"

let quantiles_origin_response_header_receive_duration_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP75"

let quantiles_origin_response_header_receive_duration_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP90"

let quantiles_origin_response_header_receive_duration_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP95"

let quantiles_origin_response_header_receive_duration_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP999"

let quantiles_origin_response_header_receive_duration_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originResponseHeaderReceiveDurationMsP99"

let quantiles_origin_tcp_handshake_duration_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP25"

let quantiles_origin_tcp_handshake_duration_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP50"

let quantiles_origin_tcp_handshake_duration_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP75"

let quantiles_origin_tcp_handshake_duration_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP90"

let quantiles_origin_tcp_handshake_duration_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP95"

let quantiles_origin_tcp_handshake_duration_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP999"

let quantiles_origin_tcp_handshake_duration_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTcpHandshakeDurationMsP99"

let quantiles_origin_tls_handshake_duration_ms_p25 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP25"

let quantiles_origin_tls_handshake_duration_ms_p50 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP50"

let quantiles_origin_tls_handshake_duration_ms_p75 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP75"

let quantiles_origin_tls_handshake_duration_ms_p90 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP90"

let quantiles_origin_tls_handshake_duration_ms_p95 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP95"

let quantiles_origin_tls_handshake_duration_ms_p999 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP999"

let quantiles_origin_tls_handshake_duration_ms_p99 :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "quantiles_originTlsHandshakeDurationMsP99"

let ratio_status4xx : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ratio_status4xx"

let ratio_status5xx : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "ratio_status5xx"

let request_source : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "requestSource"

let sample_interval : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sampleInterval"

let schema_validation_learned_outcome :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "schemaValidationLearnedOutcome"

let schema_validation_uploaded_outcome :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "schemaValidationUploadedOutcome"

let security_action : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "securityAction"

let security_source : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "securitySource"

let session_id_hash : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sessionIdHash"

let sum_bot_detection_id_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_botDetectionIdArray"

let sum_bot_detection_id_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_botDetectionIdCountArray"

let sum_bot_detection_id_response_bytes_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_botDetectionIdResponseBytesArray"

let sum_bot_detection_tag_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_botDetectionTagArray"

let sum_bot_detection_tag_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_botDetectionTagCountArray"

let sum_client_request_accept_content_type_category_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_clientRequestAcceptContentTypeCategoryArray"

let sum_client_request_accept_content_type_category_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_clientRequestAcceptContentTypeCategoryCountArray"

let sum_cross_zone_subrequests :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_crossZoneSubrequests"

let sum_edge_dns_response_time_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_edgeDnsResponseTimeMs"

let sum_edge_request_bytes :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_edgeRequestBytes"

let sum_edge_response_bytes :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_edgeResponseBytes"

let sum_edge_time_to_first_byte_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_edgeTimeToFirstByteMs"

let sum_fraud_detection_id_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_fraudDetectionIdArray"

let sum_fraud_detection_id_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_fraudDetectionIdCountArray"

let sum_fraud_detection_tag_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_fraudDetectionTagArray"

let sum_fraud_detection_tag_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_fraudDetectionTagCountArray"

let sum_origin_response_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originResponseDurationMs"

let sum_origin_response_header_receive_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originResponseHeaderReceiveDurationMs"

let sum_origin_tcp_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originTcpHandshakeDurationMs"

let sum_origin_tls_handshake_duration_ms :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_originTlsHandshakeDurationMs"

let sum_product_match_product_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_productMatchProductArray"

let sum_product_match_product_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_productMatchProductCountArray"

let sum_product_match_ruleset_id_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_productMatchRulesetIdArray"

let sum_product_match_ruleset_id_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_productMatchRulesetIdCountArray"

let sum_rules_metadata_key_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rulesMetadataKeyArray"

let sum_rules_metadata_key_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_rulesMetadataKeyCountArray"

let sum_visits : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_visits"

let sum_waf_request_signature_categories_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wafRequestSignatureCategoriesArray"

let sum_waf_request_signature_categories_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wafRequestSignatureCategoriesCountArray"

let sum_waf_request_signature_refs_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wafRequestSignatureRefsArray"

let sum_waf_request_signature_refs_count_array :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "sum_wafRequestSignatureRefsCountArray"

let threat_intel_ip_datasets :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "threatIntelIpDatasets"

let threat_intel_ip_event_ids :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "threatIntelIpEventIds"

let upper_tier_colo_name :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "upperTierColoName"

let user_agent_browser : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column
    =
  Order.column "userAgentBrowser"

let user_agent_os : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "userAgentOS"

let user_agent_os_2 : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "userAgentOs"

let user_agent : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "userAgent"

let verified_bot_category :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "verifiedBotCategory"

let waf_attack_score_class :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafAttackScoreClass"

let waf_attack_score : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafAttackScore"

let waf_path_traversal_attack_score :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafPathTraversalAttackScore"

let waf_rce_attack_score :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafRceAttackScore"

let waf_request_signature_categories :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafRequestSignatureCategories"

let waf_request_signature_refs :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafRequestSignatureRefs"

let waf_sqli_attack_score :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafSqliAttackScore"

let waf_xss_attack_score :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "wafXssAttackScore"

let web_assets_labels_managed :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "webAssetsLabelsManaged"

let web_assets_operation_id :
    [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "webAssetsOperationId"

let x_requested_with : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "xRequestedWith"

let zone_version : [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Order.column =
  Order.column "zoneVersion"
