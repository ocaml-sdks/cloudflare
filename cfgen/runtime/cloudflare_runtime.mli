(** Runtime support for the generated Cloudflare API bindings.

    Generated operations do not perform any I/O. They return an {!op}: a
    description of the HTTP request and of how to decode the response. A
    transport runs it: {!to_http} gives the HTTP request to send and
    {!of_http} decodes the HTTP response. [Cloudflare_curl] (native) and
    [Cloudflare_brr] ([fetch], in Workers and browsers) are such transports. *)

module String_map : Map.S with type key = string and type 'a t = 'a Map.Make(String).t

type meth = [ `GET | `POST | `PUT | `PATCH | `DELETE ]

type body =
  | Json_body : 'a Jsont.t * 'a -> body  (** A JSON body, with its codec. *)
  | Raw_body of { content_type : string; data : string }
      (** Any other body (bytes), e.g. [application/octet-stream]. *)

type raw = { status : int; headers : (string * string) list; body : string }
(** A whole HTTP response (header names in lowercase). *)

type 'a response =
  | Json : 'a Jsont.t -> 'a response
      (** The whole response body. For most operations, the codec reads
          the [result] member of Cloudflare's response envelope (see
          {!result_jsont} and {!page_jsont}). *)
  | Text : string response  (** Any non-JSON body, as raw bytes. *)
  | Empty : unit response
  | Raw : raw response
      (** The undecoded response (for 2xx statuses). Generated operations
          never use it; replace [response] in an op to get headers. *)

type 'a op = {
  meth : meth;
  path : string;  (** Absolute path, already percent-encoded. *)
  query : (string * string) list;  (** Not encoded. *)
  headers : (string * string) list;  (** Extra request headers. *)
  body : body option;
  response : 'a response;
}
(** A request returning a value of type ['a] on success. *)

val make :
  meth:meth ->
  path:string ->
  ?query:(string * string) list ->
  ?headers:(string * string) list ->
  ?body:body ->
  response:'a response ->
  unit ->
  'a op

val base_url : string
(** [https://api.cloudflare.com/client/v4] *)

val path_segment : string -> string
(** Percent-encode a path parameter. *)

(** Query string helpers used by the generated code. *)
module Query : sig
  val opt : string -> ('a -> string) -> 'a option -> (string * string) list
  val list : string -> ('a -> string) -> 'a list -> (string * string) list
  val opt_list : string -> ('a -> string) -> 'a list option -> (string * string) list
  val float : float -> string
  val json : 'a Jsont.t -> 'a -> string
end

(** {1 Response envelopes}

    Successful responses look like
    [{"success": true, "errors": [], "messages": [], "result": ...}], with
    a [result_info] member for paginated lists. Generated operations return
    the [result] only. *)

val result_jsont : ?zero:'a -> 'a Jsont.t -> 'a Jsont.t
(** The [result] member of an envelope. With [zero], a [null] or absent
    [result] decodes to [zero]. *)

val unit_result_jsont : unit Jsont.t
(** An envelope whose [result] is ignored. *)

type page_info = {
  page : int option;
  per_page : int option;
  count : int option;  (** Number of items on this page. *)
  total_count : int option;
  total_pages : int option;
  cursor : string option;  (** Cursor of the next page, in cursor mode. *)
}

type 'a page = { items : 'a list; info : page_info option }
(** One page of a paginated list. *)

val page_jsont : 'a Jsont.t -> 'a page Jsont.t

val next_page : 'a page op -> 'a page -> 'a page op option
(** [next_page op p] is the request for the page after [p], [op] being the
    request that returned [p], or [None] if [p] is the last page. Uses the
    cursor when the response has one, and the page number otherwise. *)

(** {1 Untagged unions}

    Used by generated code for [oneOf]/[anyOf] schemas without a tag:
    alternatives are chosen by the JSON value's kind, and objects by their
    member names; candidates are tried in that order until one decodes. *)

module Untagged : sig
  type kind =
    | Object of string list * string list
        (** Known member names, required member names. *)
    | Any_object
    | String
    | Enum of string list
        (** A string among these values only (generated enums accept any
            string, through their [Other] case). *)
    | Number
    | Integer
    | Bool
    | Array
    | Any

  type 'a case

  val case : kind -> 'b Jsont.t -> ('b -> 'a) -> 'a case

  val decode : other:(Jsont.json -> 'a) -> 'a case list -> Jsont.json -> 'a
  (** Objects: candidates with all their required members present and no
      unknown member come first, then those with their required members
      present (most known members first), then the others. [other] when
      nothing decodes. *)

  val encode : 'b Jsont.t -> 'b -> Jsont.json
end

(** {1 Tagged unions}

    Used by generated code so that an object whose tag is unknown keeps its
    tag: [Other j] holds the whole object, tag member included, and encodes
    back to it. jsont does not pass the tag to the case decoders, so the tag
    codec records it on a stack (nested unions push and pop in LIFO order). *)

module Tagged : sig
  type t

  val create : name:string -> t
  (** For a union whose tag member is [name]. *)

  val tag_jsont : t -> string Jsont.t
  (** The codec of the tag member. *)

  val known : t -> unit
  (** In the decoder of a known case. *)

  val other : t -> Jsont.json -> Jsont.json
  (** In the decoder of the [Other] case: the members with the tag added back. *)

  val encode_other : t -> Jsont.json -> Jsont.json
  (** In the encoder of [Other j]: [j] without its tag member, which is
      encoded by {!tag_jsont}. *)
end

(** {1 Lenient decoding} *)

val lenient : 'a -> 'a Jsont.t -> 'a Jsont.t
(** [lenient zero t] decodes like [t], but decodes [null] as [zero]. Used for
    members the specification marks as required and not nullable, which the
    API nevertheless sometimes sends as [null] (as the official Go SDK does,
    which decodes them to the zero value). Encoding is unchanged. *)

(** {1 Errors} *)

type message = {
  code : int;
  message : string;
  documentation_url : string option;
}

type error =
  | Api of { status : int; errors : message list; messages : message list }
      (** The API answered with an error (non-2xx status). *)
  | Unexpected of { status : int; reason : string; body : string }
      (** The response body could not be decoded. *)
  | Transport of string  (** No HTTP response (network, TLS, ...). *)
  | Runtime of string
      (** A call to a Worker binding (KV, R2, ...) failed; the message of
          the JavaScript exception. *)

val failure_jsont : (message list * message list) Jsont.t
(** The body of a failed request ([success: false]). *)

val pp_error : Format.formatter -> error -> unit

(** {1 Transports} *)

type auth =
  | Token of string  (** API token (recommended). *)
  | Key of { email : string; key : string }  (** Legacy global API key. *)

type http_request = {
  meth : string;
  url : string;
  headers : (string * string) list;
  body : string option;
}

val to_http : ?base_url:string -> auth:auth -> 'a op -> http_request
(** The HTTP request for an operation. [base_url] defaults to {!base_url}. *)

val of_http : ?headers:(string * string) list -> 'a op -> status:int -> string -> ('a, error) result
(** Decode the HTTP response (status, headers and body) of an operation. *)
