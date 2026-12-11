(** R2 through an R2 bucket binding, in a Worker.

    {b R2} is Cloudflare's object store: a {b bucket} holds {b objects},
    which are byte strings stored under keys. This module implements
    {!Cloudflare_r2.S}, which [Cloudflare_r2_lwt] also implements
    over the REST API, so code written against that interface runs in a
    Worker and natively. The binding can do more, and this module adds:
    - streaming, to serve or store an object without holding it in memory;
    - full object details, {!object_info};
    - reads of part of an object, and reads that depend on the stored
      object, with {!get_object};
    - writes with HTTP metadata, checksums and conditions, with
      {!put_object};
    - uploads of large objects in parts, with {!Multipart}.

    This handler serves an object without reading it into memory:
    {[
      let serve_file req env _ctx =
        let open Lwt.Syntax in
        let module W = Cloudflare_worker in
        let bucket = W.R2.of_env env "FILES" in
        let+ o = W.R2.get_stream bucket (W.Request.path req) in
        match o with
        | Some (_info, body) -> W.Response.stream body
        | None -> W.Response.text ~status:404 "not found"
    ]} *)

include Cloudflare_r2.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "FILES"] is the bucket bound as [FILES] in the Worker's
    environment. Nothing is checked until the first call. *)

(** {1 Streaming} *)

val get_stream :
  t -> string -> (Cloudflare_r2.info * Cloudflare_stream.t) option Lwt.t
(** [get_stream bucket key] is the object's details and its body, as a
    stream to pass to {!Cloudflare_worker.Response.stream}, for instance,
    or [None] if there is no such object. *)

val put_stream :
  ?content_type:string ->
  ?length:float ->
  t ->
  string ->
  Cloudflare_stream.t ->
  unit Lwt.t
(** [put_stream bucket key s] stores the bytes of [s] under [key]. R2 needs
    to know the length of a streamed body in advance. A request body with
    a [Content-Length] header has one. For a stream made in OCaml, such as
    by {!Cloudflare_stream.of_chunks}, give its [length] in bytes. *)

val put_with_metadata :
  ?content_type:string ->
  custom_metadata:(string * string) list ->
  t ->
  string ->
  string ->
  unit Lwt.t
(** [put_with_metadata bucket key value ~custom_metadata] stores [value]
    under [key], with {b custom metadata}: pairs of strings that R2 keeps
    with the object. Only the binding can set them, not the REST API. *)

val custom_metadata : t -> string -> (string * string) list option Lwt.t
(** [custom_metadata bucket key] is the custom metadata of the object, or
    [None] if there is no such object. *)

(** {1 Object details}

    What R2 knows about an object, beyond {!Cloudflare_r2.info}. Sizes,
    offsets and times are floats, since they can exceed an OCaml [int]
    under wasm_of_ocaml. *)

type checksums = {
  md5 : string option;  (** The MD5 digest. *)
  sha1 : string option;  (** The SHA-1 digest. *)
  sha256 : string option;  (** The SHA-256 digest. *)
  sha384 : string option;  (** The SHA-384 digest. *)
  sha512 : string option;  (** The SHA-512 digest. *)
}
(** The digests of an object, in lowercase hexadecimal. R2 computes the MD5
    of an object uploaded in one piece, but not of one uploaded in parts.
    The others are there only if the upload gave them. *)

type http_metadata = {
  content_type : string option;  (** For the [Content-Type] header. *)
  content_language : string option;  (** For the [Content-Language] header. *)
  content_disposition : string option;
      (** For the [Content-Disposition] header. *)
  content_encoding : string option;  (** For the [Content-Encoding] header. *)
  cache_control : string option;  (** For the [Cache-Control] header. *)
  cache_expiry : float option;
      (** For the [Expires] header, in milliseconds since the Unix epoch. *)
}
(** The {b HTTP metadata} of an object: values stored with it for the
    headers of the responses that serve it. *)

val http_metadata :
  ?content_type:string ->
  ?content_language:string ->
  ?content_disposition:string ->
  ?content_encoding:string ->
  ?cache_control:string ->
  ?cache_expiry:float ->
  unit ->
  http_metadata
(** The HTTP metadata with these values, for {!put_object} and
    {!Multipart.create}. *)

(** A part of an object, in bytes. *)
type range =
  | Bytes of { offset : float; length : float option }
      (** [length] bytes from [offset], or up to the end when [length] is
          [None]. *)
  | Suffix of float  (** The last [n] bytes. *)

type object_info = {
  key : string;  (** The object's key. *)
  version : string;
      (** An identifier that changes with each upload under the key. *)
  size : float;
      (** The size of the whole object in bytes, also for a read of part of it. *)
  etag : string;  (** The object's etag, without quotes. *)
  http_etag : string;  (** The etag with quotes, for an [ETag] header. *)
  uploaded : float;
      (** When the object was uploaded, in milliseconds since the Unix epoch. *)
  storage_class : string;
      (** ["Standard"] or ["InfrequentAccess"]. [wrangler dev] gives the
          empty string. *)
  checksums : checksums;  (** The object's digests. *)
  http_metadata : http_metadata;  (** The object's HTTP metadata. *)
  custom_metadata : (string * string) list;
      (** The object's custom metadata. *)
  range : range option;
      (** For a read, the part of the object that it returned: the whole
          object without [range]. [wrangler dev] gives the whole object for
          {!head_object} too. [None] in what {!put_object} returns. *)
}
(** The details of an object. *)

val to_info : object_info -> Cloudflare_r2.info
(** The details that {!Cloudflare_r2.S} knows about. *)

val head_object : t -> string -> object_info option Lwt.t
(** [head_object bucket key] is the details of the object, or [None] if
    there is no such object. *)

(** {1 Ranged and conditional reads} *)

type conditional
(** A {b condition} on the stored object, which a read or a write
    requires. It works as the HTTP headers [If-Match], [If-None-Match],
    [If-Unmodified-Since] and [If-Modified-Since] do. *)

val conditional :
  ?etag_matches:string ->
  ?etag_does_not_match:string ->
  ?uploaded_before:float ->
  ?uploaded_after:float ->
  ?seconds_granularity:bool ->
  unit ->
  conditional
(** The condition that all the given tests hold. Etags are without quotes,
    as {!object_info.etag} gives them, and ["*"] matches any object: a put
    with [~etag_does_not_match:"*"] only creates an object that does not
    exist yet. Times are in milliseconds since the Unix epoch. With
    [~seconds_granularity:true], they are compared to the second, as HTTP
    dates are. *)

(** The result of a read. *)
type 'body read =
  | Body of object_info * 'body
      (** The object exists and the condition holds. *)
  | Precondition_failed of object_info
      (** The object exists, but the condition does not hold. *)
  | Missing  (** There is no such object. *)

val get_object :
  ?range:range -> ?only_if:conditional -> t -> string -> string read Lwt.t
(** [get_object bucket key] reads the object, or the part of it that
    [range] gives, if the condition [only_if] holds. The promise fails with
    [Cloudflare_lwt.Error] when [range] starts past the end of the
    object. *)

val get_object_stream :
  ?range:range ->
  ?only_if:conditional ->
  t ->
  string ->
  Cloudflare_stream.t read Lwt.t
(** As {!get_object}, with the body as a stream. *)

(** {1 Writes with options} *)

type checksum =
  | Md5 of string  (** In hexadecimal, like the others. *)
  | Sha1 of string
  | Sha256 of string
  | Sha384 of string
  | Sha512 of string
      (** The expected digest of the bytes uploaded. A put whose bytes do not
    match it fails, with [Cloudflare_lwt.Error], and stores nothing. *)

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
(** [put_object bucket key value] stores [value] under [key], and returns
    the details of the object that R2 stored. With [only_if], it stores
    nothing and returns [None] when the condition does not hold. For
    instance, [~only_if:(conditional ~etag_matches:e ())] replaces the
    object only if it is still the version whose etag is [e]. *)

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
(** As {!put_object}, with the bytes read from a stream. [length] is as for
    {!put_stream}. *)

(** {1 Multipart uploads}

    A {b multipart upload} stores a large object in parts, which can be
    uploaded in parallel, and from several requests: an upload is resumed
    from its key and its id. All parts but the last must have the same
    size, of at least 5 MiB, and there are at most 10,000 of them. R2
    aborts an upload that is not completed within 7 days. *)

(** Multipart uploads. *)
module Multipart : sig
  type upload
  (** A multipart upload in progress. *)

  type part = {
    part_number : int;  (** The part's number. *)
    etag : string;  (** The part's etag, which R2 gave when it was uploaded. *)
  }
  (** A part that has been uploaded, as {!complete} needs it. It is plain
      data, which can be kept to complete the upload from another
      request. *)

  val create :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?storage_class:string ->
    t ->
    string ->
    upload Lwt.t
  (** [create bucket key] starts uploading an object under [key]. *)

  val resume : t -> string -> string -> upload
  (** [resume bucket key upload_id] is the upload of [key] that {!create}
      started with the id [upload_id]. Nothing is checked until the next
      call on it. *)

  val key : upload -> string
  (** The key of the object being uploaded. *)

  val upload_id : upload -> string
  (** The upload's id, for {!resume}. *)

  val upload_part : upload -> int -> string -> part Lwt.t
  (** [upload_part u n bytes] uploads [bytes] as part number [n], from 1 to
      10,000. The promise fails with [Cloudflare_lwt.Error] if the upload
      was completed, aborted, or does not exist. *)

  val upload_part_stream :
    ?length:float -> upload -> int -> Cloudflare_stream.t -> part Lwt.t
  (** As {!upload_part}, with the bytes read from a stream. [length] is as
      for {!put_stream}. *)

  val complete : upload -> part list -> object_info Lwt.t
  (** [complete u parts] assembles [parts], in the order of their numbers,
      into the object, and returns its details. The promise fails with
      [Cloudflare_lwt.Error] if a part other than the last is too
      small. *)

  val abort : upload -> unit Lwt.t
  (** Discards the upload and its parts. *)
end
