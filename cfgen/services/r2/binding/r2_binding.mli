(** R2 through an R2 bucket binding, inside a Worker.

    Beyond {!Cloudflare_r2.S}: streaming, full object details
    ({!object_info}), ranged and conditional reads ({!get_object}), writes
    with HTTP metadata, checksums and preconditions ({!put_object}), and
    multipart uploads ({!Multipart}). *)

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

(** {1 Object details}

    What the binding knows about an object, beyond {!Cloudflare_r2.info}.
    Sizes, offsets and times are floats: they can exceed wasm_of_ocaml's
    31-bit ints. *)

type checksums = {
  md5 : string option;  (** Lowercase hex, like the others. *)
  sha1 : string option;
  sha256 : string option;
  sha384 : string option;
  sha512 : string option;
}
(** R2 computes the MD5 of objects uploaded in one piece (not of multipart
    ones); the others are there only if they were given at upload. *)

type http_metadata = {
  content_type : string option;
  content_language : string option;
  content_disposition : string option;
  content_encoding : string option;
  cache_control : string option;
  cache_expiry : float option;  (** Milliseconds since the Unix epoch. *)
}
(** Stored with the object, for the headers of responses that serve it. *)

val http_metadata :
  ?content_type:string ->
  ?content_language:string ->
  ?content_disposition:string ->
  ?content_encoding:string ->
  ?cache_control:string ->
  ?cache_expiry:float ->
  unit ->
  http_metadata

type range =
  | Bytes of { offset : float; length : float option }
      (** [length] bytes from [offset], or up to the end if [None]. *)
  | Suffix of float  (** The last [n] bytes. *)

type object_info = {
  key : string;
  version : string;  (** Changes with each upload of the key. *)
  size : float;  (** Bytes, of the whole object (also for ranged reads). *)
  etag : string;  (** Without quotes. *)
  http_etag : string;  (** With quotes, for an [ETag] header. *)
  uploaded : float;  (** Milliseconds since the Unix epoch. *)
  storage_class : string;
      (** ["Standard"] or ["InfrequentAccess"]; empty in wrangler's local
          simulation. *)
  checksums : checksums;
  http_metadata : http_metadata;
  custom_metadata : (string * string) list;
  range : range option;
      (** The bytes a read returns, as offset and length: the whole object
          without [~range], and for {!head_object} (locally at least).
          [None] for a put. *)
}

val to_info : object_info -> Cloudflare_r2.info

val head_object : t -> string -> object_info option Lwt.t
(** [None] if the object does not exist. *)

(** {1 Ranged and conditional reads} *)

type conditional
(** A precondition on the stored object, as with the HTTP headers
    [If-Match], [If-None-Match], [If-Unmodified-Since] and
    [If-Modified-Since]. *)

val conditional :
  ?etag_matches:string ->
  ?etag_does_not_match:string ->
  ?uploaded_before:float ->
  ?uploaded_after:float ->
  ?seconds_granularity:bool ->
  unit ->
  conditional
(** Etags are without quotes ({!object_info.etag}); ["*"] matches any
    object, so a put with [~etag_does_not_match:"*"] only creates. Times are
    milliseconds since the Unix epoch; with [seconds_granularity], they are
    compared to the second, like HTTP dates. *)

type 'body read =
  | Body of object_info * 'body
  | Precondition_failed of object_info
      (** The object exists, but [only_if] does not hold. *)
  | Missing

val get_object : ?range:range -> ?only_if:conditional -> t -> string -> string read Lwt.t
(** The object, or its [range], if it exists and [only_if] holds. A range
    starting past the end fails, with [Cloudflare_lwt.Error]. *)

val get_object_stream :
  ?range:range -> ?only_if:conditional -> t -> string -> Cloudflare_stream.t read Lwt.t
(** {!get_object}, with the body as a stream. *)

(** {1 Writes with options} *)

type checksum =
  | Md5 of string  (** In hex. *)
  | Sha1 of string
  | Sha256 of string
  | Sha384 of string
  | Sha512 of string
(** The expected digest of the uploaded bytes (one algorithm per put): a
    put whose body does not match fails, with [Cloudflare_lwt.Error], and
    stores nothing. *)

val put_object :
  ?http_metadata:http_metadata ->
  ?custom_metadata:(string * string) list ->
  ?checksum:checksum ->
  ?storage_class:string ->
  ?only_if:conditional ->
  t ->
  string ->
  string ->
  object_info option Lwt.t
(** Store an object, and return what R2 stored. [None] if [only_if] does
    not hold (for instance [~only_if:(conditional ~etag_matches:e ())] to
    replace only the version with etag [e]); nothing is stored then. *)

val put_object_stream :
  ?http_metadata:http_metadata ->
  ?custom_metadata:(string * string) list ->
  ?checksum:checksum ->
  ?storage_class:string ->
  ?only_if:conditional ->
  ?length:float ->
  t ->
  string ->
  Cloudflare_stream.t ->
  object_info option Lwt.t
(** {!put_object}, from a stream; [length] as for {!put_stream}. *)

(** {1 Multipart uploads}

    For large objects, uploaded in parts (possibly in parallel, possibly
    from several requests: an upload is resumed by its key and id). On R2,
    all parts except the last must have the same size, of at least 5 MiB,
    and there are at most 10,000 of them. *)

module Multipart : sig
  type upload

  type part = { part_number : int; etag : string }
  (** An uploaded part, for {!complete}. It is plain data: keep it to
      complete the upload from another request. *)

  val create :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?storage_class:string ->
    t ->
    string ->
    upload Lwt.t
  (** Start uploading an object with this key. *)

  val resume : t -> string -> string -> upload
  (** [resume bucket key upload_id]: an upload started by {!create}.
      Nothing is checked until the next call on it. *)

  val key : upload -> string
  val upload_id : upload -> string

  val upload_part : upload -> int -> string -> part Lwt.t
  (** [upload_part u n bytes] uploads part [n] (from 1 to 10,000). It
      fails if the upload was completed or aborted, or does not exist. *)

  val upload_part_stream : ?length:float -> upload -> int -> Cloudflare_stream.t -> part Lwt.t
  (** {!upload_part} from a stream; [length] as for {!put_stream}. *)

  val complete : upload -> part list -> object_info Lwt.t
  (** Assemble the parts, in the order of their numbers, into the object.
      Parts that are too small make it fail. *)

  val abort : upload -> unit Lwt.t
  (** Discard the upload and its parts. *)
end
