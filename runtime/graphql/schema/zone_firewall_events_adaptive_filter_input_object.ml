(** The input object [ZoneFirewallEventsAdaptiveFilter_InputObject]. *)

open Graphql_select

type t = Types.zone_firewall_events_adaptive_filter_input_object

(** [make conditions] is the filter of the [conditions] on its columns, such as
    [Filter.eq c v], from the library's [Filter]. *)
let make :
    [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] Filter.condition list -> t
    =
  Filter.make

let action :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "action" Jsont.string

let api_gateway_matched_endpoint :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "apiGatewayMatchedEndpoint" Jsont.string

let api_gateway_matched_host :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "apiGatewayMatchedHost" Jsont.string

let bot_detection_ids :
    ( int64,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "botDetectionIds" Scalar.int

let bot_detection_tags :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "botDetectionTags" Jsont.string

let bot_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "botScore" Jsont.int

let bot_score_src_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "botScoreSrcName" Jsont.string

let client_asn_description :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientASNDescription" Jsont.string

let client_asn :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientAsn" Jsont.string

let client_asn_description_2 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientAsnDescription" Jsont.string

let client_country_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientCountryName" Jsont.string

let client_ip :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIP" Jsont.string

let client_ip_class :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIPClass" Jsont.string

let client_ip_2 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIp" Jsont.string

let client_ip_class_2 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientIpClass" Jsont.string

let client_referer_host :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRefererHost" Jsont.string

let client_referer_path :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRefererPath" Jsont.string

let client_referer_query :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRefererQuery" Jsont.string

let client_referer_scheme :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRefererScheme" Jsont.string

let client_request_http_host :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPHost" Jsont.string

let client_request_http_method_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPMethodName" Jsont.string

let client_request_http_protocol :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHTTPProtocol" Jsont.string

let client_request_http_host_2 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHttpHost" Jsont.string

let client_request_http_method_name_2 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestHttpMethodName" Jsont.string

let client_request_path :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestPath" Jsont.string

let client_request_protocol :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestProtocol" Jsont.string

let client_request_query :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestQuery" Jsont.string

let client_request_scheme :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "clientRequestScheme" Jsont.string

let content_scan_has_failed :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanHasFailed" Jsont.int

let content_scan_num_malicious_obj :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanNumMaliciousObj" Jsont.int

let content_scan_num_obj :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "contentScanNumObj" Jsont.int

let content_scan_obj_results :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjResults" Jsont.string

let content_scan_obj_sizes :
    ( int64,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjSizes" Scalar.int

let content_scan_obj_types :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "contentScanObjTypes" Jsont.string

let date :
    ( Ptime.date,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "date" Scalar.date

let datetime :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetime" Scalar.date_time

let datetime_fifteen_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFifteenMinutes" Scalar.date_time

let datetime_five_minutes :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeFiveMinutes" Scalar.date_time

let datetime_hour :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeHour" Scalar.date_time

let datetime_minute :
    ( Ptime.t,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "datetimeMinute" Scalar.date_time

let description :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "description" Jsont.string

let edge_colo_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeColoName" Jsont.string

let edge_response_status :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "edgeResponseStatus" Jsont.int

let firewall_for_ai_any_pii_category :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiAnyPiiCategory" Jsont.int

let firewall_for_ai_custom_topic_categories_scores_min :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "firewallForAiCustomTopicCategoriesScoresMin"
    Jsont.int

let firewall_for_ai_injection_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiInjectionScore" Jsont.int

let firewall_for_ai_pii_categories :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiPiiCategories" Jsont.string

let firewall_for_ai_unsafe_topic_categories :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "firewallForAiUnsafeTopicCategories" Jsont.string

let fraud_attack :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudAttack" Jsont.string

let fraud_detection_ids :
    ( int64,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudDetectionIds" Scalar.int

let fraud_detection_tags :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudDetectionTags" Jsont.string

let fraud_email_risk :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudEmailRisk" Jsont.string

let fraud_event_type :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudEventType" Jsont.string

let fraud_user_id :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "fraudUserId" Jsont.string

let http_application_version :
    ( int64,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "httpApplicationVersion" Scalar.int

let ja3_hash :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "ja3Hash" Jsont.string

let ja4 :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "ja4" Jsont.string

let js_detection_passed :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "jsDetectionPassed" Jsont.string

let kind :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "kind" Jsont.string

let leaked_credential_check_result :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "leakedCredentialCheckResult" Jsont.string

let match_index :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "matchIndex" Jsont.int

let origin_response_status :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "originResponseStatus" Jsont.int

let originator_ray_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "originatorRayName" Jsont.string

let ray_name :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "rayName" Jsont.string

let ref :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "ref" Jsont.string

let rule_id :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "ruleId" Jsont.string

let ruleset_id :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "rulesetId" Jsont.string

let sample_interval :
    ( int64,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "sampleInterval" Scalar.int

let source :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "source" Jsont.string

let user_agent :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "userAgent" Jsont.string

let verified_bot_category :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "verifiedBotCategory" Jsont.string

let waf_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafAttackScore" Jsont.int

let waf_attack_score_class :
    ( string,
      Filter.text,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "wafAttackScoreClass" Jsont.string

let waf_ml_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafMlAttackScore" Jsont.int

let waf_ml_sqli_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafMlSqliAttackScore" Jsont.int

let waf_ml_xss_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafMlXssAttackScore" Jsont.int

let waf_path_traversal_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafPathTraversalAttackScore" Jsont.int

let waf_rce_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafRceAttackScore" Jsont.int

let waf_request_signature_categories :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "wafRequestSignatureCategories" Jsont.string

let waf_request_signature_refs :
    ( string,
      Filter.array,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "wafRequestSignatureRefs" Jsont.string

let waf_sqli_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafSqliAttackScore" Jsont.int

let waf_xss_attack_score :
    ( int,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column ~list:Filter.bytes "wafXssAttackScore" Jsont.int

let zone_version :
    ( int64,
      Filter.ordered,
      [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] )
    Filter.column =
  Filter.column "zoneVersion" Scalar.int
