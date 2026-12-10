(** The object type [ZoneFirewallEventsAdaptive].

    Raw Firewall events with adaptive sampling *)

open Graphql_select

type t = Types.zone_firewall_events_adaptive

(** The code of the first-class action the Cloudflare Firewall took on this
    request *)
let action : (string, t) Selection.t =
  Field.scalar "action" "string" Field.(non_null named) Jsont.string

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

(** The final score originated from bot management detections. *)
let bot_score : (int, t) Selection.t =
  Field.scalar "botScore" "uint8" Field.(non_null named) Jsont.int

(** Name of the source detection which generated the bot management score. *)
let bot_score_src_name : (string, t) Selection.t =
  Field.scalar "botScoreSrcName" "string" Field.(non_null named) Jsont.string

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

(** The ASN number of the visitor *)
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

include (
  struct
    let client_ip : (string, t) Selection.t =
      Field.scalar "clientIP" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val client_ip : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use clientIp instead."]
      (** The visitor's IP address (IPv4 or IPv6) *)
    end)

include (
  struct
    let client_ip_class : (string, t) Selection.t =
      Field.scalar "clientIPClass" "string" Field.(non_null named) Jsont.string
  end :
    sig
      val client_ip_class : (string, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use clientIpClass instead."]
      (** The classification of the visitor's IP address, possible values are:
          unknown | clean | badHost | searchEngine | allowlist | greylist |
          monitoringService | securityScanner | noRecord | scan | backupService
          | mobilePlatform | tor *)
    end)

(** The visitor's IP address (IPv4 or IPv6) *)
let client_ip_2 : (string, t) Selection.t =
  Field.scalar "clientIp" "string" Field.(non_null named) Jsont.string

(** The classification of the visitor's IP address, possible values are: unknown
    | clean | badHost | searchEngine | allowlist | greylist | monitoringService
    | securityScanner | noRecord | scan | backupService | mobilePlatform | tor
*)
let client_ip_class_2 : (string, t) Selection.t =
  Field.scalar "clientIpClass" "string" Field.(non_null named) Jsont.string

(** The referer host *)
let client_referer_host : (string, t) Selection.t =
  Field.scalar "clientRefererHost" "string" Field.(non_null named) Jsont.string

(** The referer path requested by visitor *)
let client_referer_path : (string, t) Selection.t =
  Field.scalar "clientRefererPath" "string" Field.(non_null named) Jsont.string

(** The referer query-string was requested by the visitor *)
let client_referer_query : (string, t) Selection.t =
  Field.scalar "clientRefererQuery" "string" Field.(non_null named) Jsont.string

(** The referer url scheme requested by the visitor *)
let client_referer_scheme : (string, t) Selection.t =
  Field.scalar "clientRefererScheme" "string"
    Field.(non_null named)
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
      (** The HTTP hostname requested by the visitor *)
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
      (** The HTTP method used by the visitor *)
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
      (** The version of HTTP protocol requested by the visitor *)
    end)

(** The HTTP hostname requested by the visitor *)
let client_request_http_host_2 : (string, t) Selection.t =
  Field.scalar "clientRequestHttpHost" "string"
    Field.(non_null named)
    Jsont.string

(** The HTTP method used by the visitor *)
let client_request_http_method_name_2 : (string, t) Selection.t =
  Field.scalar "clientRequestHttpMethodName" "string"
    Field.(non_null named)
    Jsont.string

(** The path requested by visitor *)
let client_request_path : (string, t) Selection.t =
  Field.scalar "clientRequestPath" "string" Field.(non_null named) Jsont.string

(** The version of HTTP protocol requested by the visitor *)
let client_request_protocol : (string, t) Selection.t =
  Field.scalar "clientRequestProtocol" "string"
    Field.(non_null named)
    Jsont.string

(** The query-string was requested by the visitor *)
let client_request_query : (string, t) Selection.t =
  Field.scalar "clientRequestQuery" "string" Field.(non_null named) Jsont.string

(** The url scheme requested by the visitor *)
let client_request_scheme : (string, t) Selection.t =
  Field.scalar "clientRequestScheme" "string"
    Field.(non_null named)
    Jsont.string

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

(** The description of the rule triggered by this request *)
let description : (string, t) Selection.t =
  Field.scalar "description" "string" Field.(non_null named) Jsont.string

(** The airport code of the Cloudflare datacenter that served this request *)
let edge_colo_name : (string, t) Selection.t =
  Field.scalar "edgeColoName" "string" Field.(non_null named) Jsont.string

(** HTTP response status code returned to browser *)
let edge_response_status : (int, t) Selection.t =
  Field.scalar "edgeResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** Whether firewallForAiPiiCategories is non empty. 0 if empty, 1 if not empty.
*)
let firewall_for_ai_any_pii_category : (int, t) Selection.t =
  Field.scalar "firewallForAiAnyPiiCategory" "int8"
    Field.(non_null named)
    Jsont.int

(** Corresponds to the Ruleset field cf.llm.prompt.custom_topic_categories. *)
let firewall_for_ai_custom_topic_categories
    (sel :
      ( 'a,
        Types
        .zone_firewall_events_adaptive_firewall_for_ai_custom_topic_categories_elem
      )
      Selection.t) : ('a list, t) Selection.t =
  Field.obj "firewallForAiCustomTopicCategories"
    "ZoneFirewallEventsAdaptiveFirewallForAiCustomTopicCategoriesElem"
    Field.(non_null (list (non_null named)))
    sel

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

(** MD5 hash of the JA3 TLS fingerprint *)
let ja3_hash : (string, t) Selection.t =
  Field.scalar "ja3Hash" "string" Field.(non_null named) Jsont.string

(** JA4 TLS fingerprint *)
let ja4 : (string, t) Selection.t =
  Field.scalar "ja4" "string" Field.(non_null named) Jsont.string

(** Inter-request statistics computed for this JA4 across Cloudflare's entire
    global edge network *)
let ja4_signals
    (sel :
      ('a, Types.zone_firewall_events_adaptive_ja4_signals_elem) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "ja4Signals" "ZoneFirewallEventsAdaptiveJa4SignalsElem"
    Field.(non_null (list (non_null named)))
    sel

(** Whether the request passed background JavaScript Detection *)
let js_detection_passed : (string, t) Selection.t =
  Field.scalar "jsDetectionPassed" "string" Field.(non_null named) Jsont.string

(** The kind of event, currently only possible values are: firewall *)
let kind : (string, t) Selection.t =
  Field.scalar "kind" "string" Field.(non_null named) Jsont.string

(** The distinct result of checking for leaked credentials *)
let leaked_credential_check_result : (string, t) Selection.t =
  Field.scalar "leakedCredentialCheckResult" "string"
    Field.(non_null named)
    Jsont.string

(** Rules match index in the chain *)
let match_index : (int, t) Selection.t =
  Field.scalar "matchIndex" "uint16" Field.(non_null named) Jsont.int

(** Additional product-specific information. Metadata is organized in key:value
    pairs *)
let metadata
    (sel : ('a, Types.zone_firewall_events_adaptive_metadata_elem) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "metadata" "ZoneFirewallEventsAdaptiveMetadataElem"
    Field.(non_null (list (non_null named)))
    sel

(** HTTP origin response status code returned to browser *)
let origin_response_status : (int, t) Selection.t =
  Field.scalar "originResponseStatus" "uint16" Field.(non_null named) Jsont.int

(** The RayId of the request that issued the challenge/jschallenge *)
let originator_ray_name : (string, t) Selection.t =
  Field.scalar "originatorRayName" "string" Field.(non_null named) Jsont.string

(** The RayId of the request *)
let ray_name : (string, t) Selection.t =
  Field.scalar "rayName" "string" Field.(non_null named) Jsont.string

(** The ref-field is a user-defined rule identifier that can be set via the API
    for some firewall products and allows users to label their rules
    individually alongside cloudflare provided identifiers (only available to
    entitled customers) *)
let ref : (string, t) Selection.t =
  Field.scalar "ref" "string" Field.(non_null named) Jsont.string

(** The Cloudflare security product-specific RuleId triggered by this request *)
let rule_id : (string, t) Selection.t =
  Field.scalar "ruleId" "string" Field.(non_null named) Jsont.string

(** The Cloudflare security product-specific RulesetId triggered by this request
*)
let ruleset_id : (string, t) Selection.t =
  Field.scalar "rulesetId" "string" Field.(non_null named) Jsont.string

(** ABR sample interval *)
let sample_interval : (int64, t) Selection.t =
  Field.scalar "sampleInterval" "uint32" Field.(non_null named) Scalar.int

(** The Cloudflare security product triggered by this request *)
let source : (string, t) Selection.t =
  Field.scalar "source" "string" Field.(non_null named) Jsont.string

(** visitor's user-agent string *)
let user_agent : (string, t) Selection.t =
  Field.scalar "userAgent" "string" Field.(non_null named) Jsont.string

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

include (
  struct
    let waf_ml_attack_score : (int, t) Selection.t =
      Field.scalar "wafMlAttackScore" "uint8" Field.(non_null named) Jsont.int
  end :
    sig
      val waf_ml_attack_score : (int, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use wafAttackScore instead."]
      (** Beta. Overall request score generated by the WAF detection module *)
    end)

include (
  struct
    let waf_ml_sqli_attack_score : (int, t) Selection.t =
      Field.scalar "wafMlSqliAttackScore" "uint8"
        Field.(non_null named)
        Jsont.int
  end :
    sig
      val waf_ml_sqli_attack_score : (int, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use wafSqliAttackScore instead."]
      (** Beta. WAF score for a SQLi attack *)
    end)

include (
  struct
    let waf_ml_xss_attack_score : (int, t) Selection.t =
      Field.scalar "wafMlXssAttackScore" "uint8"
        Field.(non_null named)
        Jsont.int
  end :
    sig
      val waf_ml_xss_attack_score : (int, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use wafXssAttackScore instead."]
      (** Beta. WAF score for a XSS attack *)
    end)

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

(** The version of a zone *)
let zone_version : (int64, t) Selection.t =
  Field.scalar "zoneVersion" "uint64" Field.(non_null named) Scalar.int
