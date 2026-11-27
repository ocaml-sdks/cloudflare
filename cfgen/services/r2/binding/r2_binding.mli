(** R2 through an R2 bucket binding, inside a Worker. *)

include Cloudflare_r2.S

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

val put_with_metadata :
  ?content_type:string -> custom_metadata:(string * string) list -> t -> string -> string -> unit Lwt.t

val custom_metadata : t -> string -> (string * string) list option Lwt.t
(** The custom metadata of an object, if it exists. *)
