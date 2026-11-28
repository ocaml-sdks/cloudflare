(** R2 through an R2 bucket binding, inside a Worker. *)

include Cloudflare_r2.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

(** {1 Streaming} *)

val get_stream : t -> string -> (Cloudflare_r2.info * Cloudflare_stream.t) option Lwt.t
(** The object's body as a stream (e.g. for {!Cloudflare_worker.Response.stream}). *)

val put_stream : ?content_type:string -> ?length:float -> t -> string -> Cloudflare_stream.t -> unit Lwt.t
(** R2 needs the length of a streamed body. Pass [length] for streams of
    unknown length (e.g. from {!Cloudflare_stream.of_chunks}); request bodies
    with a [Content-Length] already have one. *)

val put_with_metadata :
  ?content_type:string -> custom_metadata:(string * string) list -> t -> string -> string -> unit Lwt.t

val custom_metadata : t -> string -> (string * string) list option Lwt.t
(** The custom metadata of an object, if it exists. *)
