(** The enum [ZoneFirewallEventsAdaptiveOrderBy]: [Order.asc c] and
    [Order.desc c] for each column [c], from the library's [Order]. *)

open Graphql_select

type t = Types.zone_firewall_events_adaptive_order_by

let action : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "action"

let api_gateway_matched_endpoint :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "apiGatewayMatchedEndpoint"

let api_gateway_matched_host :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "apiGatewayMatchedHost"

let bot_detection_ids : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "botDetectionIds"

let bot_detection_tags : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "botDetectionTags"

let bot_score_src_name : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "botScoreSrcName"

let bot_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "botScore"

let client_asn_description : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "clientASNDescription"

let client_asn_description_2 :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientAsnDescription"

let client_asn : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientAsn"

let client_country_name : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientCountryName"

let client_ip_class : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientIPClass"

let client_ip : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientIP"

let client_ip_class_2 : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientIpClass"

let client_ip_2 : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientIp"

let client_referer_host : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRefererHost"

let client_referer_path : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRefererPath"

let client_referer_query : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRefererQuery"

let client_referer_scheme : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "clientRefererScheme"

let client_request_http_host :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestHTTPHost"

let client_request_http_method_name :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestHTTPMethodName"

let client_request_http_protocol :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestHTTPProtocol"

let client_request_http_host_2 :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestHttpHost"

let client_request_http_method_name_2 :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestHttpMethodName"

let client_request_path : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestPath"

let client_request_protocol :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestProtocol"

let client_request_query : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "clientRequestQuery"

let client_request_scheme : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "clientRequestScheme"

let content_scan_has_failed :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "contentScanHasFailed"

let content_scan_num_malicious_obj :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "contentScanNumMaliciousObj"

let content_scan_num_obj : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "contentScanNumObj"

let content_scan_obj_results :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "contentScanObjResults"

let content_scan_obj_sizes : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "contentScanObjSizes"

let content_scan_obj_types : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "contentScanObjTypes"

let date : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "date"

let datetime_fifteen_minutes :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeFifteenMinutes"

let datetime_five_minutes : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "datetimeFiveMinutes"

let datetime_hour : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeHour"

let datetime_minute : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "datetimeMinute"

let datetime : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "datetime"

let description : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "description"

let edge_colo_name : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "edgeColoName"

let edge_response_status : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "edgeResponseStatus"

let firewall_for_ai_any_pii_category :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "firewallForAiAnyPiiCategory"

let firewall_for_ai_custom_topic_categories_scores_min :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "firewallForAiCustomTopicCategoriesScoresMin"

let firewall_for_ai_injection_score :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "firewallForAiInjectionScore"

let firewall_for_ai_pii_categories :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "firewallForAiPiiCategories"

let firewall_for_ai_unsafe_topic_categories :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "firewallForAiUnsafeTopicCategories"

let fraud_attack : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudAttack"

let fraud_detection_ids : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudDetectionIds"

let fraud_detection_tags : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudDetectionTags"

let fraud_email_risk : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudEmailRisk"

let fraud_event_type : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudEventType"

let fraud_user_id : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "fraudUserId"

let http_application_version :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "httpApplicationVersion"

let ja3_hash : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "ja3Hash"

let ja4 : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "ja4"

let js_detection_passed : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "jsDetectionPassed"

let kind : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "kind"

let leaked_credential_check_result :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "leakedCredentialCheckResult"

let match_index : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "matchIndex"

let origin_response_status : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "originResponseStatus"

let originator_ray_name : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "originatorRayName"

let ray_name : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "rayName"

let ref : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "ref"

let rule_id : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "ruleId"

let ruleset_id : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "rulesetId"

let sample_interval : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "sampleInterval"

let source : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "source"

let user_agent : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "userAgent"

let verified_bot_category : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "verifiedBotCategory"

let visibility : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "visibility"

let waf_attack_score_class : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "wafAttackScoreClass"

let waf_attack_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafAttackScore"

let waf_ml_attack_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafMlAttackScore"

let waf_ml_sqli_attack_score :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafMlSqliAttackScore"

let waf_ml_xss_attack_score :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafMlXssAttackScore"

let waf_path_traversal_attack_score :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafPathTraversalAttackScore"

let waf_rce_attack_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafRceAttackScore"

let waf_request_signature_categories :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafRequestSignatureCategories"

let waf_request_signature_refs :
    [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafRequestSignatureRefs"

let waf_sqli_attack_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column
    =
  Order.column "wafSqliAttackScore"

let waf_xss_attack_score : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "wafXssAttackScore"

let zone_version : [ `ZoneFirewallEventsAdaptiveOrderBy ] Order.column =
  Order.column "zoneVersion"
