(** The object type [ZoneHttpRequests1hGroupsClientHttpVersionMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_client_http_version_map_elem_2

include (
  struct
    let client_http_protocol : (string, t) Selection.t =
      Field.scalar "clientHTTPProtocol" "string"
        Field.(non_null named)
        Jsont.string
  end :
    sig
      val client_http_protocol : (string, t) Selection.t
      [@@ocaml.deprecated
        "Field is deprecated. Use clientHttpProtocol instead."]
      (** HTTP version *)
    end)

(** HTTP version *)
let client_http_protocol_2 : (string, t) Selection.t =
  Field.scalar "clientHttpProtocol" "string" Field.(non_null named) Jsont.string

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
