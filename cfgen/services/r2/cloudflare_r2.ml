type info = { key : string; size : float; etag : string; content_type : string option }
type page = { objects : info list; prefixes : string list; cursor : string option }

module type S = sig
  type t

  val head : t -> string -> info option Lwt.t
  val get : t -> string -> (info * string) option Lwt.t
  val put : ?content_type:string -> t -> string -> string -> unit Lwt.t
  val delete : t -> string -> unit Lwt.t
  val list : ?prefix:string -> ?delimiter:string -> ?limit:int -> ?cursor:string -> t -> page Lwt.t
end

let unquote s =
  let n = String.length s in
  if n >= 2 && s.[0] = '"' && s.[n - 1] = '"' then String.sub s 1 (n - 2) else s
