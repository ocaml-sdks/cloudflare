(** The object type [ZoneHttpRequests1hGroupsClientSslMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1h_groups_client_ssl_map_elem_2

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
      (** Protocol version *)
    end)

(** Protocol version *)
let client_ssl_protocol_2 : (string, t) Selection.t =
  Field.scalar "clientSslProtocol" "string" Field.(non_null named) Jsont.string

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int
