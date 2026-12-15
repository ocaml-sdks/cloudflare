(** The object type [ZoneHttpRequests1dGroupsSum]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_sum

let browser_map
    (sel : ('a, Types.zone_http_requests1d_groups_browser_map_elem) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "browserMap" "ZoneHttpRequests1dGroupsBrowserMapElem"
    Field.(non_null (list (non_null named)))
    sel

(** Bytes returned to client *)
let bytes : (int64, t) Selection.t =
  Field.scalar "bytes" "uint64" Field.(non_null named) Scalar.int

(** Bytes returned to client from cache *)
let cached_bytes : (int64, t) Selection.t =
  Field.scalar "cachedBytes" "uint64" Field.(non_null named) Scalar.int

(** Requests served from cache *)
let cached_requests : (int64, t) Selection.t =
  Field.scalar "cachedRequests" "uint64" Field.(non_null named) Scalar.int

include (
  struct
    let client_http_version_map
        (sel :
          ( 'a,
            Types.zone_http_requests1d_groups_client_http_version_map_elem )
          Selection.t) : ('a list, t) Selection.t =
      Field.obj "clientHTTPVersionMap"
        "ZoneHttpRequests1dGroupsClientHTTPVersionMapElem"
        Field.(non_null (list (non_null named)))
        sel
  end :
    sig
      val client_http_version_map :
        ( 'a,
          Types.zone_http_requests1d_groups_client_http_version_map_elem )
        Selection.t ->
        ('a list, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientHttpVersionMap instead."]
    end)

let client_http_version_map_2
    (sel :
      ( 'a,
        Types.zone_http_requests1d_groups_client_http_version_map_elem_2 )
      Selection.t) : ('a list, t) Selection.t =
  Field.obj "clientHttpVersionMap"
    "ZoneHttpRequests1dGroupsClientHttpVersionMapElem"
    Field.(non_null (list (non_null named)))
    sel

include (
  struct
    let client_ssl_map
        (sel :
          ( 'a,
            Types.zone_http_requests1d_groups_client_ssl_map_elem )
          Selection.t) : ('a list, t) Selection.t =
      Field.obj "clientSSLMap" "ZoneHttpRequests1dGroupsClientSSLMapElem"
        Field.(non_null (list (non_null named)))
        sel
  end :
    sig
      val client_ssl_map :
        ('a, Types.zone_http_requests1d_groups_client_ssl_map_elem) Selection.t ->
        ('a list, t) Selection.t
      [@@ocaml.deprecated "Field is deprecated. Use clientSslMap instead."]
    end)

let client_ssl_map_2
    (sel :
      ('a, Types.zone_http_requests1d_groups_client_ssl_map_elem_2) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "clientSslMap" "ZoneHttpRequests1dGroupsClientSslMapElem"
    Field.(non_null (list (non_null named)))
    sel

let content_type_map
    (sel :
      ('a, Types.zone_http_requests1d_groups_content_type_map_elem) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "contentTypeMap" "ZoneHttpRequests1dGroupsContentTypeMapElem"
    Field.(non_null (list (non_null named)))
    sel

let country_map
    (sel : ('a, Types.zone_http_requests1d_groups_country_map_elem) Selection.t)
    : ('a list, t) Selection.t =
  Field.obj "countryMap" "ZoneHttpRequests1dGroupsCountryMapElem"
    Field.(non_null (list (non_null named)))
    sel

(** Bytes sent from client *)
let edge_request_bytes : (int64, t) Selection.t =
  Field.scalar "edgeRequestBytes" "uint64" Field.(non_null named) Scalar.int

(** Bytes returned to client using SSL/TLS protocol *)
let encrypted_bytes : (int64, t) Selection.t =
  Field.scalar "encryptedBytes" "uint64" Field.(non_null named) Scalar.int

(** Requests served using SSL/TLS protocol *)
let encrypted_requests : (int64, t) Selection.t =
  Field.scalar "encryptedRequests" "uint64" Field.(non_null named) Scalar.int

let ip_class_map
    (sel :
      ('a, Types.zone_http_requests1d_groups_ip_class_map_elem) Selection.t) :
    ('a list, t) Selection.t =
  Field.obj "ipClassMap" "ZoneHttpRequests1dGroupsIpClassMapElem"
    Field.(non_null (list (non_null named)))
    sel

(** Successful requests for HTML content *)
let page_views : (int64, t) Selection.t =
  Field.scalar "pageViews" "uint64" Field.(non_null named) Scalar.int

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

let response_status_map
    (sel :
      ( 'a,
        Types.zone_http_requests1d_groups_response_status_map_elem )
      Selection.t) : ('a list, t) Selection.t =
  Field.obj "responseStatusMap" "ZoneHttpRequests1dGroupsResponseStatusMapElem"
    Field.(non_null (list (non_null named)))
    sel

let threat_pathing_map
    (sel :
      ( 'a,
        Types.zone_http_requests1d_groups_threat_pathing_map_elem )
      Selection.t) : ('a list, t) Selection.t =
  Field.obj "threatPathingMap" "ZoneHttpRequests1dGroupsThreatPathingMapElem"
    Field.(non_null (list (non_null named)))
    sel

include (
  struct
    let threats : (int64, t) Selection.t =
      Field.scalar "threats" "uint64" Field.(non_null named) Scalar.int
  end :
    sig
      val threats : (int64, t) Selection.t
      [@@ocaml.deprecated
        "Replaced by more granular information in \
         <code>firewallEventsAdaptive*</code> nodes"]
      (** Requests classified as threats *)
    end)
