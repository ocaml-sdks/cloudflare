(** The object type [ZoneHttpRequests1dGroupsCountryMapElem]. *)

open Graphql_select

type t = Types.zone_http_requests1d_groups_country_map_elem

(** Bytes returned to client *)
let bytes : (int64, t) Selection.t =
  Field.scalar "bytes" "uint64" Field.(non_null named) Scalar.int

(** Country from which request originated *)
let client_country_name : (string, t) Selection.t =
  Field.scalar "clientCountryName" "string" Field.(non_null named) Jsont.string

let requests : (int64, t) Selection.t =
  Field.scalar "requests" "uint64" Field.(non_null named) Scalar.int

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
