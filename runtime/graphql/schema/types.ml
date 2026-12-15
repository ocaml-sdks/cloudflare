(** The schema's types, with no values: the phantom types of its objects,
    interfaces and unions, its connections, enums, custom scalars and input
    objects. The modules of the types refer to each other through these, without
    recursive modules. *)

type query = Graphql_select.query
type mutation = Graphql_select.mutation

type any
(** The type of the identifiers that the schema does not tie to a type. *)

(* Objects, interfaces and unions. *)

type account_ai_inference_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups.t
*)

type account_ai_inference_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_confidence.t
*)

type account_ai_inference_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_dimensions.t
*)

type account_ai_inference_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_sum.t
*)

type account_ai_inference_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_sum_confidence.t
*)

type account_browser_rendering_api_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_browser_rendering_api_adaptive_groups.t
*)

type account_browser_rendering_api_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_browser_rendering_api_adaptive_groups_confidence.t
*)

type account_browser_rendering_api_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_browser_rendering_api_adaptive_groups_dimensions.t
*)

type account_containers_metrics_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups.t
*)

type account_containers_metrics_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_avg.t
*)

type account_containers_metrics_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_confidence.t
*)

type account_containers_metrics_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_dimensions.t
*)

type account_containers_metrics_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_max.t
*)

type account_containers_metrics_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_quantiles.t
*)

type account_containers_metrics_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_sum.t
*)

type account_containers_metrics_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_sum_confidence.t
*)

type account_d1_analytics_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups.t
*)

type account_d1_analytics_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_avg.t
*)

type account_d1_analytics_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_confidence.t
*)

type account_d1_analytics_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_dimensions.t
*)

type account_d1_analytics_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_quantiles.t
*)

type account_d1_analytics_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_sum.t
*)

type account_d1_analytics_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_sum_confidence.t
*)

type account_d1_queries_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups.t *)

type account_d1_queries_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_avg.t
*)

type account_d1_queries_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_confidence.t
*)

type account_d1_queries_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_dimensions.t
*)

type account_d1_queries_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_quantiles.t
*)

type account_d1_queries_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_sum.t
*)

type account_d1_queries_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_sum_confidence.t
*)

type account_d1_storage_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_d1_storage_adaptive_groups.t *)

type account_d1_storage_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_d1_storage_adaptive_groups_dimensions.t
*)

type account_d1_storage_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_d1_storage_adaptive_groups_max.t
*)

type account_durable_objects_invocations_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups.t
*)

type account_durable_objects_invocations_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_avg.t
*)

type account_durable_objects_invocations_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_confidence.t
*)

type account_durable_objects_invocations_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_dimensions.t
*)

type account_durable_objects_invocations_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_max.t
*)

type account_durable_objects_invocations_adaptive_groups_min
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_min.t
*)

type account_durable_objects_invocations_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_quantiles.t
*)

type account_durable_objects_invocations_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_sum.t
*)

type account_durable_objects_invocations_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_sum_confidence.t
*)

type account_durable_objects_periodic_groups
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups.t
*)

type account_durable_objects_periodic_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_avg.t
*)

type account_durable_objects_periodic_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_confidence.t
*)

type account_durable_objects_periodic_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_dimensions.t
*)

type account_durable_objects_periodic_groups_max
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_max.t
*)

type account_durable_objects_periodic_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_quantiles.t
*)

type account_durable_objects_periodic_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_sum.t
*)

type account_durable_objects_periodic_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_sum_confidence.t
*)

type account_durable_objects_sql_storage_groups
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_sql_storage_groups.t
*)

type account_durable_objects_sql_storage_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_sql_storage_groups_dimensions.t
*)

type account_durable_objects_sql_storage_groups_max
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_sql_storage_groups_max.t
*)

type account_durable_objects_storage_groups
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_storage_groups.t
*)

type account_durable_objects_storage_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_storage_groups_dimensions.t
*)

type account_durable_objects_storage_groups_max
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_storage_groups_max.t
*)

type account_email_sending_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_email_sending_adaptive_groups.t
*)

type account_email_sending_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_email_sending_adaptive_groups_confidence.t
*)

type account_email_sending_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_email_sending_adaptive_groups_dimensions.t
*)

type account_hyperdrive_queries_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups.t
*)

type account_hyperdrive_queries_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_avg.t
*)

type account_hyperdrive_queries_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_confidence.t
*)

type account_hyperdrive_queries_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_dimensions.t
*)

type account_hyperdrive_queries_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_sum.t
*)

type account_hyperdrive_queries_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_sum_confidence.t
*)

type account_images_requests_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups.t
*)

type account_images_requests_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_avg.t
*)

type account_images_requests_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_confidence.t
*)

type account_images_requests_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_dimensions.t
*)

type account_images_requests_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_sum.t
*)

type account_images_requests_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_sum_confidence.t
*)

type account_kv_operations_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups.t
*)

type account_kv_operations_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_avg.t
*)

type account_kv_operations_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_confidence.t
*)

type account_kv_operations_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_dimensions.t
*)

type account_kv_operations_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_max.t
*)

type account_kv_operations_adaptive_groups_min
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_min.t
*)

type account_kv_operations_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_quantiles.t
*)

type account_kv_operations_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_sum.t
*)

type account_kv_operations_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_sum_confidence.t
*)

type account_kv_storage_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_kv_storage_adaptive_groups.t *)

type account_kv_storage_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_kv_storage_adaptive_groups_dimensions.t
*)

type account_kv_storage_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_kv_storage_adaptive_groups_max.t
*)

type account_queue_backlog_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_queue_backlog_adaptive_groups.t
*)

type account_queue_backlog_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_queue_backlog_adaptive_groups_avg.t
*)

type account_queue_backlog_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_queue_backlog_adaptive_groups_dimensions.t
*)

type account_queue_consumer_metrics_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_queue_consumer_metrics_adaptive_groups.t
*)

type account_queue_consumer_metrics_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_queue_consumer_metrics_adaptive_groups_avg.t
*)

type account_queue_consumer_metrics_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_queue_consumer_metrics_adaptive_groups_dimensions.t
*)

type account_queue_message_operations_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups.t
*)

type account_queue_message_operations_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_avg.t
*)

type account_queue_message_operations_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_confidence.t
*)

type account_queue_message_operations_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_dimensions.t
*)

type account_queue_message_operations_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_max.t
*)

type account_queue_message_operations_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_sum.t
*)

type account_queue_message_operations_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_sum_confidence.t
*)

type account_r2_operations_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups.t
*)

type account_r2_operations_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_confidence.t
*)

type account_r2_operations_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_dimensions.t
*)

type account_r2_operations_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_quantiles.t
*)

type account_r2_operations_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_sum.t
*)

type account_r2_operations_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_sum_confidence.t
*)

type account_r2_storage_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_r2_storage_adaptive_groups.t *)

type account_r2_storage_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_r2_storage_adaptive_groups_dimensions.t
*)

type account_r2_storage_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_r2_storage_adaptive_groups_max.t
*)

type account_vectorize_v2_queries_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups.t
*)

type account_vectorize_v2_queries_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_avg.t
*)

type account_vectorize_v2_queries_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_confidence.t
*)

type account_vectorize_v2_queries_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_dimensions.t
*)

type account_vectorize_v2_queries_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_quantiles.t
*)

type account_vectorize_v2_queries_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_sum.t
*)

type account_vectorize_v2_queries_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_sum_confidence.t
*)

type account_vectorize_v2_storage_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_storage_adaptive_groups.t
*)

type account_vectorize_v2_storage_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_storage_adaptive_groups_dimensions.t
*)

type account_vectorize_v2_storage_adaptive_groups_max
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_storage_adaptive_groups_max.t
*)

type account_workers_analytics_engine_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_workers_analytics_engine_adaptive_groups.t
*)

type account_workers_analytics_engine_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_workers_analytics_engine_adaptive_groups_confidence.t
*)

type account_workers_analytics_engine_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_workers_analytics_engine_adaptive_groups_dimensions.t
*)

type account_workers_invocations_adaptive
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive.t
*)

type account_workers_invocations_adaptive_avg
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_avg.t
*)

type account_workers_invocations_adaptive_confidence
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_confidence.t
*)

type account_workers_invocations_adaptive_dimensions
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_dimensions.t
*)

type account_workers_invocations_adaptive_max
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_max.t
*)

type account_workers_invocations_adaptive_min
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_min.t
*)

type account_workers_invocations_adaptive_quantiles
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_quantiles.t
*)

type account_workers_invocations_adaptive_sum
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_sum.t
*)

type account_workers_invocations_adaptive_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_sum_confidence.t
*)

type account_workers_subrequests_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups.t
*)

type account_workers_subrequests_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_avg.t
*)

type account_workers_subrequests_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_confidence.t
*)

type account_workers_subrequests_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_dimensions.t
*)

type account_workers_subrequests_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_quantiles.t
*)

type account_workers_subrequests_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_sum.t
*)

type account_workers_subrequests_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_sum_confidence.t
*)

type account_workflows_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups.t *)

type account_workflows_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_avg.t
*)

type account_workflows_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_confidence.t
*)

type account_workflows_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_dimensions.t
*)

type account_workflows_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_sum.t
*)

type account_workflows_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_sum_confidence.t
*)

type confidence
(** @canonical Cloudflare_graphql_schema.Confidence.t *)

type zone_dns_analytics_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups.t *)

type zone_dns_analytics_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_avg.t
*)

type zone_dns_analytics_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_confidence.t
*)

type zone_dns_analytics_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_dimensions.t
*)

type zone_dns_analytics_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_quantiles.t
*)

type zone_dns_analytics_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_sum.t
*)

type zone_dns_analytics_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_sum_confidence.t
*)

type zone_email_routing_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Zone_email_routing_adaptive_groups.t *)

type zone_email_routing_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Zone_email_routing_adaptive_groups_confidence.t
*)

type zone_email_routing_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_email_routing_adaptive_groups_dimensions.t
*)

type zone_firewall_events_adaptive
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive.t *)

type zone_firewall_events_adaptive_firewall_for_ai_custom_topic_categories_elem
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive_firewall_for_ai_custom_topic_categories_elem.t
*)

type zone_firewall_events_adaptive_ja4_signals_elem
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive_ja4_signals_elem.t
*)

type zone_firewall_events_adaptive_metadata_elem
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive_metadata_elem.t
*)

type zone_http_requests1d_groups
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups.t *)

type zone_http_requests1d_groups_avg
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_avg.t *)

type zone_http_requests1d_groups_browser_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_browser_map_elem.t
*)

type zone_http_requests1d_groups_client_http_version_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_client_http_version_map_elem.t
*)

type zone_http_requests1d_groups_client_http_version_map_elem_2
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_client_http_version_map_elem_2.t
*)

type zone_http_requests1d_groups_client_ssl_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_client_ssl_map_elem.t
*)

type zone_http_requests1d_groups_client_ssl_map_elem_2
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_client_ssl_map_elem_2.t
*)

type zone_http_requests1d_groups_content_type_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_content_type_map_elem.t
*)

type zone_http_requests1d_groups_country_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_country_map_elem.t
*)

type zone_http_requests1d_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_dimensions.t
*)

type zone_http_requests1d_groups_ip_class_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_ip_class_map_elem.t
*)

type zone_http_requests1d_groups_response_status_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_response_status_map_elem.t
*)

type zone_http_requests1d_groups_sum
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_sum.t *)

type zone_http_requests1d_groups_threat_pathing_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_threat_pathing_map_elem.t
*)

type zone_http_requests1d_groups_uniq
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_uniq.t *)

type zone_http_requests1h_groups
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups.t *)

type zone_http_requests1h_groups_avg
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_avg.t *)

type zone_http_requests1h_groups_browser_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_browser_map_elem.t
*)

type zone_http_requests1h_groups_client_http_version_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_client_http_version_map_elem.t
*)

type zone_http_requests1h_groups_client_http_version_map_elem_2
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_client_http_version_map_elem_2.t
*)

type zone_http_requests1h_groups_client_ssl_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_client_ssl_map_elem.t
*)

type zone_http_requests1h_groups_client_ssl_map_elem_2
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_client_ssl_map_elem_2.t
*)

type zone_http_requests1h_groups_content_type_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_content_type_map_elem.t
*)

type zone_http_requests1h_groups_country_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_country_map_elem.t
*)

type zone_http_requests1h_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_dimensions.t
*)

type zone_http_requests1h_groups_ip_class_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_ip_class_map_elem.t
*)

type zone_http_requests1h_groups_response_status_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_response_status_map_elem.t
*)

type zone_http_requests1h_groups_sum
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_sum.t *)

type zone_http_requests1h_groups_threat_pathing_map_elem
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_threat_pathing_map_elem.t
*)

type zone_http_requests1h_groups_uniq
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_uniq.t *)

type zone_http_requests_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups.t *)

type zone_http_requests_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_avg.t
*)

type zone_http_requests_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_confidence.t
*)

type zone_http_requests_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_dimensions.t
*)

type zone_http_requests_adaptive_groups_quantiles
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_quantiles.t
*)

type zone_http_requests_adaptive_groups_ratio
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_ratio.t
*)

type zone_http_requests_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_sum.t
*)

type zone_http_requests_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_sum_confidence.t
*)

type zone_workers_zone_invocations_adaptive_groups
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups.t
*)

type zone_workers_zone_invocations_adaptive_groups_avg
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_avg.t
*)

type zone_workers_zone_invocations_adaptive_groups_confidence
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_confidence.t
*)

type zone_workers_zone_invocations_adaptive_groups_dimensions
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_dimensions.t
*)

type zone_workers_zone_invocations_adaptive_groups_sum
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_sum.t
*)

type zone_workers_zone_invocations_adaptive_groups_sum_confidence
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_sum_confidence.t
*)

type account
(** @canonical Cloudflare_graphql_schema.Account.t *)

type viewer
(** @canonical Cloudflare_graphql_schema.Viewer.t *)

type zone
(** @canonical Cloudflare_graphql_schema.Zone.t *)

(* Orders. *)

type account_ai_inference_adaptive_groups_order_by =
  [ `AccountAiInferenceAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_order_by.t
*)

type account_browser_rendering_api_adaptive_groups_order_by =
  [ `AccountBrowserRenderingApiAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_browser_rendering_api_adaptive_groups_order_by.t
*)

type account_containers_metrics_adaptive_groups_order_by =
  [ `AccountContainersMetricsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_order_by.t
*)

type account_d1_analytics_adaptive_groups_order_by =
  [ `AccountD1AnalyticsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_order_by.t
*)

type account_d1_queries_adaptive_groups_order_by =
  [ `AccountD1QueriesAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_order_by.t
*)

type account_d1_storage_adaptive_groups_order_by =
  [ `AccountD1StorageAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_d1_storage_adaptive_groups_order_by.t
*)

type account_durable_objects_invocations_adaptive_groups_order_by =
  [ `AccountDurableObjectsInvocationsAdaptiveGroupsOrderBy ]
  Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_order_by.t
*)

type account_durable_objects_periodic_groups_order_by =
  [ `AccountDurableObjectsPeriodicGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_order_by.t
*)

type account_durable_objects_sql_storage_groups_order_by =
  [ `AccountDurableObjectsSqlStorageGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_sql_storage_groups_order_by.t
*)

type account_durable_objects_storage_groups_order_by =
  [ `AccountDurableObjectsStorageGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_storage_groups_order_by.t
*)

type account_email_sending_adaptive_groups_order_by =
  [ `AccountEmailSendingAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_email_sending_adaptive_groups_order_by.t
*)

type account_hyperdrive_queries_adaptive_groups_order_by =
  [ `AccountHyperdriveQueriesAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_order_by.t
*)

type account_images_requests_adaptive_groups_order_by =
  [ `AccountImagesRequestsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_order_by.t
*)

type account_kv_operations_adaptive_groups_order_by =
  [ `AccountKvOperationsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_order_by.t
*)

type account_kv_storage_adaptive_groups_order_by =
  [ `AccountKvStorageAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_kv_storage_adaptive_groups_order_by.t
*)

type account_queue_backlog_adaptive_groups_order_by =
  [ `AccountQueueBacklogAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_queue_backlog_adaptive_groups_order_by.t
*)

type account_queue_consumer_metrics_adaptive_groups_order_by =
  [ `AccountQueueConsumerMetricsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_queue_consumer_metrics_adaptive_groups_order_by.t
*)

type account_queue_message_operations_adaptive_groups_order_by =
  [ `AccountQueueMessageOperationsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_order_by.t
*)

type account_r2_operations_adaptive_groups_order_by =
  [ `AccountR2OperationsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_order_by.t
*)

type account_r2_storage_adaptive_groups_order_by =
  [ `AccountR2StorageAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_r2_storage_adaptive_groups_order_by.t
*)

type account_vectorize_v2_queries_adaptive_groups_order_by =
  [ `AccountVectorizeV2QueriesAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_order_by.t
*)

type account_vectorize_v2_storage_adaptive_groups_order_by =
  [ `AccountVectorizeV2StorageAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_storage_adaptive_groups_order_by.t
*)

type account_workers_analytics_engine_adaptive_groups_order_by =
  [ `AccountWorkersAnalyticsEngineAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_workers_analytics_engine_adaptive_groups_order_by.t
*)

type account_workers_invocations_adaptive_order_by =
  [ `AccountWorkersInvocationsAdaptiveOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_order_by.t
*)

type account_workers_subrequests_adaptive_groups_order_by =
  [ `AccountWorkersSubrequestsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_order_by.t
*)

type account_workflows_adaptive_groups_order_by =
  [ `AccountWorkflowsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_order_by.t
*)

type zone_dns_analytics_adaptive_groups_order_by =
  [ `ZoneDnsAnalyticsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_order_by.t
*)

type zone_email_routing_adaptive_groups_order_by =
  [ `ZoneEmailRoutingAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_email_routing_adaptive_groups_order_by.t
*)

type zone_firewall_events_adaptive_order_by =
  [ `ZoneFirewallEventsAdaptiveOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive_order_by.t
*)

type zone_http_requests1d_groups_order_by =
  [ `ZoneHttpRequests1dGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_order_by.t
*)

type zone_http_requests1h_groups_order_by =
  [ `ZoneHttpRequests1hGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_order_by.t
*)

type zone_http_requests_adaptive_groups_order_by =
  [ `ZoneHttpRequestsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_order_by.t
*)

type zone_workers_zone_invocations_adaptive_groups_order_by =
  [ `ZoneWorkersZoneInvocationsAdaptiveGroupsOrderBy ] Graphql_select.Order.t
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_order_by.t
*)

(* Input objects. *)

type account_ai_inference_adaptive_groups_filter_input_object =
  [ `AccountAiInferenceAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_ai_inference_adaptive_groups_filter_input_object.t
*)

type account_browser_rendering_api_adaptive_groups_filter_input_object =
  [ `AccountBrowserRenderingApiAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_browser_rendering_api_adaptive_groups_filter_input_object.t
*)

type account_containers_metrics_adaptive_groups_filter_input_object =
  [ `AccountContainersMetricsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_containers_metrics_adaptive_groups_filter_input_object.t
*)

type account_d1_analytics_adaptive_groups_filter_input_object =
  [ `AccountD1AnalyticsAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_d1_analytics_adaptive_groups_filter_input_object.t
*)

type account_d1_queries_adaptive_groups_filter_input_object =
  [ `AccountD1QueriesAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_d1_queries_adaptive_groups_filter_input_object.t
*)

type account_d1_storage_adaptive_groups_filter_input_object =
  [ `AccountD1StorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_d1_storage_adaptive_groups_filter_input_object.t
*)

type account_durable_objects_invocations_adaptive_groups_filter_input_object =
  [ `AccountDurableObjectsInvocationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_invocations_adaptive_groups_filter_input_object.t
*)

type account_durable_objects_periodic_groups_filter_input_object =
  [ `AccountDurableObjectsPeriodicGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_periodic_groups_filter_input_object.t
*)

type account_durable_objects_sql_storage_groups_filter_input_object =
  [ `AccountDurableObjectsSqlStorageGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_sql_storage_groups_filter_input_object.t
*)

type account_durable_objects_storage_groups_filter_input_object =
  [ `AccountDurableObjectsStorageGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_durable_objects_storage_groups_filter_input_object.t
*)

type account_email_sending_adaptive_groups_filter_input_object =
  [ `AccountEmailSendingAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_email_sending_adaptive_groups_filter_input_object.t
*)

type account_filter_input_object =
  [ `AccountFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_filter_input_object.t *)

type account_hyperdrive_queries_adaptive_groups_filter_input_object =
  [ `AccountHyperdriveQueriesAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_hyperdrive_queries_adaptive_groups_filter_input_object.t
*)

type account_images_requests_adaptive_groups_filter_input_object =
  [ `AccountImagesRequestsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_images_requests_adaptive_groups_filter_input_object.t
*)

type account_kv_operations_adaptive_groups_filter_input_object =
  [ `AccountKvOperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_kv_operations_adaptive_groups_filter_input_object.t
*)

type account_kv_storage_adaptive_groups_filter_input_object =
  [ `AccountKvStorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_kv_storage_adaptive_groups_filter_input_object.t
*)

type account_queue_backlog_adaptive_groups_filter_input_object =
  [ `AccountQueueBacklogAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_queue_backlog_adaptive_groups_filter_input_object.t
*)

type account_queue_consumer_metrics_adaptive_groups_filter_input_object =
  [ `AccountQueueConsumerMetricsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_queue_consumer_metrics_adaptive_groups_filter_input_object.t
*)

type account_queue_message_operations_adaptive_groups_filter_input_object =
  [ `AccountQueueMessageOperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_queue_message_operations_adaptive_groups_filter_input_object.t
*)

type account_r2_operations_adaptive_groups_filter_input_object =
  [ `AccountR2OperationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_r2_operations_adaptive_groups_filter_input_object.t
*)

type account_r2_storage_adaptive_groups_filter_input_object =
  [ `AccountR2StorageAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_r2_storage_adaptive_groups_filter_input_object.t
*)

type account_vectorize_v2_queries_adaptive_groups_filter_input_object =
  [ `AccountVectorizeV2QueriesAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_queries_adaptive_groups_filter_input_object.t
*)

type account_vectorize_v2_storage_adaptive_groups_filter_input_object =
  [ `AccountVectorizeV2StorageAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_vectorize_v2_storage_adaptive_groups_filter_input_object.t
*)

type account_workers_analytics_engine_adaptive_groups_filter_input_object =
  [ `AccountWorkersAnalyticsEngineAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_workers_analytics_engine_adaptive_groups_filter_input_object.t
*)

type account_workers_invocations_adaptive_filter_input_object =
  [ `AccountWorkersInvocationsAdaptiveFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_workers_invocations_adaptive_filter_input_object.t
*)

type account_workers_subrequests_adaptive_groups_filter_input_object =
  [ `AccountWorkersSubrequestsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_workers_subrequests_adaptive_groups_filter_input_object.t
*)

type account_workflows_adaptive_groups_filter_input_object =
  [ `AccountWorkflowsAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Account_workflows_adaptive_groups_filter_input_object.t
*)

type zone_dns_analytics_adaptive_groups_filter_input_object =
  [ `ZoneDnsAnalyticsAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_dns_analytics_adaptive_groups_filter_input_object.t
*)

type zone_email_routing_adaptive_groups_filter_input_object =
  [ `ZoneEmailRoutingAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_email_routing_adaptive_groups_filter_input_object.t
*)

type zone_filter_input_object =
  [ `ZoneFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_filter_input_object.t *)

type zone_firewall_events_adaptive_filter_input_object =
  [ `ZoneFirewallEventsAdaptiveFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_firewall_events_adaptive_filter_input_object.t
*)

type zone_http_requests1d_groups_filter_input_object =
  [ `ZoneHttpRequests1dGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1d_groups_filter_input_object.t
*)

type zone_http_requests1h_groups_filter_input_object =
  [ `ZoneHttpRequests1hGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests1h_groups_filter_input_object.t
*)

type zone_http_requests_adaptive_groups_filter_input_object =
  [ `ZoneHttpRequestsAdaptiveGroupsFilter_InputObject ] Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_http_requests_adaptive_groups_filter_input_object.t
*)

type zone_workers_zone_invocations_adaptive_groups_filter_input_object =
  [ `ZoneWorkersZoneInvocationsAdaptiveGroupsFilter_InputObject ]
  Graphql_select.Input.t
(** @canonical Cloudflare_graphql_schema.Zone_workers_zone_invocations_adaptive_groups_filter_input_object.t
*)
