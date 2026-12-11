type info = {
  key : string;
  size : float;
  etag : string;
  content_type : string option;
}

type page = {
  objects : info list;
  prefixes : string list;
  cursor : string option;
}

module type S = sig
  module Io : Cloudflare_runtime.IO

  type t

  val head : t -> string -> info option Io.t
  val get : t -> string -> (info * string) option Io.t
  val put : ?content_type:string -> t -> string -> string -> unit Io.t
  val delete : t -> string -> unit Io.t

  val list :
    ?prefix:string ->
    ?delimiter:string ->
    ?limit:int ->
    ?cursor:string ->
    t ->
    page Io.t
end

let unquote s =
  let s =
    if String.length s >= 2 && (s.[0] = 'W' || s.[0] = 'w') && s.[1] = '/' then
      String.sub s 2 (String.length s - 2)
    else s
  in
  let n = String.length s in
  if n >= 2 && s.[0] = '"' && s.[n - 1] = '"' then String.sub s 1 (n - 2) else s
