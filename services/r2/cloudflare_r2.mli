(** R2 object storage: one interface, implemented through a Worker's
    binding and through the REST API.

    An R2 {b bucket} holds {b objects}: byte strings, each under a key,
    with a content type and other metadata. A Worker reaches a bucket
    through its binding, [Cloudflare_worker.R2], and any program through
    the REST API, with [Cloudflare_services_lwt.R2],
    [Cloudflare_services_eio.R2] or [Cloudflare_services_async.R2]. Each
    implements {!module-type:S}, so code written against {!module-type:S}
    runs with any of them.
    {{:https://github.com/ocaml-sdks/cloudflare/blob/main/doc/services.md}Services}
    shows how.

    {!module-type:S} holds whole objects in memory. Every implementation
    also streams them, in its own terms, with its [get_stream] and
    [put_stream]. The binding can do more, such as custom metadata,
    ranged reads and multipart uploads.

    A call that fails is a failure of the implementation's [Io], with
    {!Cloudflare_runtime.Error}. *)

type info = {
  key : string;  (** The object's key. *)
  size : float;
      (** The size of the object, in bytes. It is a float, since sizes can
          exceed the 31-bit integers of wasm_of_ocaml. It is 0 when
          unknown: a REST [get_stream] gets it from the
          [Content-Length] header, which a response may lack. *)
  etag : string;  (** The object's entity tag, without quotes. *)
  content_type : string option;  (** The content type the object was stored with, if any. *)
}
(** What R2 says of an object. *)

type page = {
  objects : info list;  (** The objects of the page, in key order. *)
  prefixes : string list;
      (** With a delimiter, the beginnings of the keys that contain it
          after the prefix, up to and including the delimiter, each listed
          once, like the subdirectories of a directory. *)
  cursor : string option;
      (** The cursor to pass to {!S.list} for the next page, or [None] on
          the last page. *)
}
(** A page of objects. *)

(** {1 The interface} *)

(** What every implementation gives. *)
module type S = sig
  module Io : Cloudflare_runtime.IO
  (** The implementation's I/O library, such as [Cloudflare_lwt.Io] for
      the Lwt implementations. Code that uses only [Io] works with any
      implementation. *)

  type t
  (** A bucket. *)

  val head : t -> string -> info option Io.t
  (** [head bucket key] is what R2 says of the object [key], or [None] if
      there is no such object. *)

  val get : t -> string -> (info * string) option Io.t
  (** [get bucket key] is the object [key], with its content, or [None] if
      there is no such object. *)

  val put : ?content_type:string -> t -> string -> string -> unit Io.t
  (** [put bucket key content] stores [content] under [key], with the
      content type [content_type], and replaces any previous object. *)

  val delete : t -> string -> unit Io.t
  (** [delete bucket key] deletes the object [key]. Deleting a missing
      object is not an error. *)

  val list : ?prefix:string -> ?delimiter:string -> ?limit:int -> ?cursor:string -> t -> page Io.t
  (** [list bucket] is a page of the objects of [bucket], in key order.
      [prefix] keeps the keys that start with it. With [delimiter], such
      as ["/"], a key that contains [delimiter] after the prefix is not
      listed: its beginning, up to and including the delimiter, goes into
      [prefixes].
      [limit] is the largest number of objects in the page, from 1 to
      1000. [cursor] asks for the page after the one that gave it. *)
end

(**/**)

val unquote : string -> string
