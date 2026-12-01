(** Runtime support for the generated Cloudflare API bindings.

    Generated operations do not perform any I/O. They return an {!op}: a
    description of the HTTP request and of how to decode the response. A
    runner executes it: {!to_http} gives the HTTP request to send and
    {!of_http} decodes the HTTP response. [Cloudflare_lwt] (native and
    Workers), [Cloudflare_eio] and [Cloudflare_async] are such runners. *)

module String_map : Map.S with type key = string and type 'a t = 'a Map.Make(String).t

type meth = [ `GET | `POST | `PUT | `PATCH | `DELETE ]

(** [multipart/form-data] bodies (RFC 7578). *)
module Multipart : sig
  type file = {
    filename : string option;
        (** The [filename] of the part's [Content-Disposition]. *)
    content_type : string option;  (** The part's [Content-Type]. *)
    data : string;  (** The contents (bytes). *)
  }
  (** The contents of a part. A text field is a [file] without filename
      nor content type. *)

  val file : ?filename:string -> ?content_type:string -> string -> file

  type part = string * file
  (** A part: its name and its contents. *)

  val text : string -> string -> part
  (** [text name value]: a text field. *)

  val json : string -> 'a Jsont.t -> 'a -> part
  (** [json name t v]: [v] as JSON, with content type [application/json]. *)

  val by_filename : string -> file -> part
  (** [by_filename name f]: a part named by [f]'s filename, or by [name] if
      [f] has none. *)

  val encode : part list -> string * string
  (** The [Content-Type] (with its boundary) and the body. The boundary is
      chosen randomly so that it occurs in no part. In part names and
      filenames, double quotes, CR and LF are percent-encoded, as browsers
      do. Raises [Invalid_argument] if a part's [content_type] contains
      CR, LF or NUL. *)
end

type body =
  | Json_body : 'a Jsont.t * 'a -> body  (** A JSON body, with its codec. *)
  | Raw_body of { content_type : string; data : string }
      (** Any other body (bytes), e.g. [application/octet-stream]. *)
  | Multipart_body of Multipart.part list  (** A [multipart/form-data] body. *)
  | Form_body of (string * string) list
      (** An [application/x-www-form-urlencoded] body: names and values,
          not encoded. *)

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

type paging = {
  cursor_param : string option;  (** The query parameter taking a cursor ([cursor], [page_token]). *)
  page_param : string option;  (** The query parameter taking a page number. *)
  offset_param : string option;  (** The query parameter taking an offset. *)
}
(** How the pages of a paginated list are selected, by query parameters
    (see {!next_page}). Generated operations say which parameters they
    accept; none, when their pages are selected in the request body. *)

val default_paging : paging
(** [cursor] and [page]. *)

type 'a op = {
  meth : meth;
  path : string;  (** Absolute path, already percent-encoded. *)
  query : (string * string) list;  (** Not encoded. *)
  headers : (string * string) list;  (** Extra request headers. *)
  body : body option;
  response : 'a response;
  paging : paging;  (** For paginated lists. *)
}
(** A request returning a value of type ['a] on success. *)

val make :
  meth:meth ->
  path:string ->
  ?query:(string * string) list ->
  ?headers:(string * string) list ->
  ?body:body ->
  ?paging:paging ->
  response:'a response ->
  unit ->
  'a op
(** [paging] defaults to {!default_paging}. *)

val base_url : string
(** [https://api.cloudflare.com/client/v4] *)

val path_segment : string -> string
(** Percent-encode a path parameter. *)

(** Query string helpers used by the generated code. *)
module Query : sig
  val opt : string -> ('a -> string) -> 'a option -> (string * string) list
  val list : string -> ('a -> string) -> 'a list -> (string * string) list
  val opt_list : string -> ('a -> string) -> 'a list option -> (string * string) list
  val csv : string -> ('a -> string) -> 'a list -> (string * string) list
  val opt_csv : string -> ('a -> string) -> 'a list option -> (string * string) list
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
  cursor : string option;
      (** Cursor of the next page: from [cursor], [cursors.after],
          [next_cursor] or [next_page_token], whichever the response has. *)
  raw : Jsont.json;  (** The whole [result_info], whatever its members. *)
}

type 'a page = { items : 'a list; info : page_info option }
(** One page of a paginated list. *)

val page_jsont : 'a Jsont.t -> 'a page Jsont.t

val list_page_jsont : items:string -> next:string -> ?more:string -> 'a Jsont.t -> 'a page Jsont.t
(** A paginated list without envelope: its items in member [items], the
    cursor of the next page in member [next] (if [more] is given, only
    while it is true): [{data, next_page}], or [{data, has_more, first_id,
    last_id}]. The operation's [paging.cursor_param] takes the cursor.
    [info.raw] is the whole response. *)

val next_page : 'a page op -> 'a page -> 'a page op option
(** [next_page op p] is the request for the page after [p], [op] being the
    request that returned [p], or [None] if [p] is the last page. It uses
    what [p] says and what [op] accepts ([op.paging]), in this order: the
    next cursor; the next page number, while the totals say there are more
    pages (or, without totals, while pages are full); the next offset.
    Raises [Invalid_argument] if [p] says there are more pages but [op]
    cannot select them by its query (e.g. a search paginated in its request
    body), rather than stop or repeat the page: [Cloudflare_lwt.all] and
    the like then fail. *)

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

  val opt_tag_jsont : t -> known:string list -> string option Jsont.t
  (** [opt_tag_jsont t ~known] decodes known tag values to [Some s] without
      pushing onto the stack, and unknown values to [None] (pushing them so
      {!other} can restore the tag member). *)

  val known : t -> unit
  (** In the decoder of a known case (for {!tag_jsont}). *)

  val other : t -> Jsont.json -> Jsont.json
  (** In the decoder of the [Other] case: the members with the tag added back. *)

  val encode_other : t -> Jsont.json -> Jsont.json
  (** In the encoder of [Other j]: [j] without its tag member, which is
      encoded by {!tag_jsont} or {!opt_tag_jsont}. *)

  val protect : (unit -> 'a) -> 'a
  (** Run a function and restore the domain-local tag stack depth on exit,
      so failed decodes or encodes never leave stale tags behind. *)
end

(** {1 Lenient decoding} *)

val lenient : 'a -> 'a Jsont.t -> 'a Jsont.t
(** [lenient zero t] decodes like [t], but decodes [null] as [zero]. Used for
    members the specification marks as required and not nullable, which the
    API nevertheless sometimes sends as [null] (as the official Go SDK does,
    which decodes them to the zero value). Encoding is unchanged. *)

val decode_json : 'a Jsont.t -> string -> ('a, string) result
(** Decode a JSON text, with an error message on one line, for people
    (e.g. a 400 response): ["Expected string but found number (at
    .notes[2].title)"]. *)

val json_error : Jsont.Error.t -> string
(** The message of {!decode_json}, for a jsont error. *)

val nullable : 'a Jsont.t -> 'a option option Jsont.t
(** [nullable t]: for an optional member that may be [null], in a type sent
    in requests. [Some (Some v)] is a value, [Some None] is [null]; the
    member is absent when the value is [None] (with [~dec_absent:None]
    and [~enc_omit:Option.is_none]). *)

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
      (** The response body could not be decoded, or was not what the
          operation expects. [body] is its start (at most 64 KiB). *)
  | Transport of string  (** No HTTP response (network, TLS, ...). *)
  | Runtime of string
      (** A call to a Worker binding (KV, R2, ...) failed (the message of
          the JavaScript exception), or a service reported a partial
          failure of an operation otherwise performed (e.g. the warnings of
          a Queues acknowledgement). *)

val failure_jsont : (message list * message list) Jsont.t
(** The body of a failed request ([success: false]). *)

val pp_error : Format.formatter -> error -> unit

(** {1 Transports} *)

type auth =
  | Token of string  (** API token (recommended). *)
  | Key of { email : string; key : string }  (** Legacy global API key. *)
  | Service_key of string
      (** User service key ([X-Auth-User-Service-Key]), accepted by the Origin
          CA certificate operations. *)

type http_request = {
  meth : string;
  url : string;
  headers : (string * string) list;
  body : string option;
}

val to_http : ?base_url:string -> ?user_agent:string -> auth:auth -> 'a op -> http_request
(** The HTTP request for an operation. [base_url] defaults to {!base_url}.
    The [User-Agent] is {!default_user_agent}, after [user_agent] if given
    (an application's name and version), unless the operation sets one. *)

val version : string
(** This library's version (["dev"] outside releases). *)

val default_user_agent : string
(** ["cloudflare-ocaml/VERSION (OCaml VERSION)"]. *)

val of_http : ?headers:(string * string) list -> 'a op -> status:int -> string -> ('a, error) result
(** Decode the HTTP response (status, headers and body) of an operation. *)

(** {1 Runners}

    Shared by the runners ([Cloudflare_lwt], [Cloudflare_eio],
    [Cloudflare_async]), which perform the requests. *)

exception Error of error
(** How the runners report failures: an API error, an undecodable response,
    a transport failure (including a timeout), or a failed Worker binding
    call. *)

(** Retries, as in Cloudflare's official SDKs: on transport errors
    (including timeouts) and on HTTP statuses 408, 409, 429 and 5xx, with
    exponential backoff and jitter, honouring [Retry-After]. *)
module Retry : sig
  type t = {
    max_retries : int;  (** Retries after the first attempt. *)
    initial_delay : float;  (** Seconds before the first retry. *)
    max_delay : float;  (** Cap on the delay between attempts (backoff). *)
    max_retry_after : float;
        (** The longest delay the server may ask for ([Retry-After]), which
            is then waited for exactly; beyond it, the request fails
            instead (default 60 s). *)
    retryable : int -> bool;  (** Which HTTP statuses are retried (default {!retryable_status}). *)
  }

  val default : t
  (** 2 retries, 0.5 s doubling up to 8 s, on {!retryable_status};
      [Retry-After] honoured up to 60 s. *)

  val none : t

  val make :
    ?max_retries:int ->
    ?initial_delay:float ->
    ?max_delay:float ->
    ?max_retry_after:float ->
    ?retryable:(int -> bool) ->
    unit ->
    t
  (** A policy, from {!default}'s values. *)

  val retryable_status : int -> bool
  (** 408, 409, 429 and 5xx, as Cloudflare's official SDKs. (Transport
      errors and timeouts are always retryable.) *)

  val retry_after : ?now:float -> (string * string) list -> float option
  (** The delay the server asks for, in seconds: [retry-after-ms]
      (milliseconds), or [Retry-After], in seconds or as an HTTP date
      (with [now], the current time in seconds since the epoch). *)

  val http_date : string -> float option
  (** An HTTP date ([Sun, 06 Nov 1994 08:49:37 GMT]), in seconds since the
      epoch. *)

  val delay : t -> attempt:int -> retry_after:float option -> float option
  (** The delay before retrying after attempt number [attempt] (from 1)
      failed with a retryable error, or [None] to give up: the server's
      delay ([retry_after]) if it asked for one, up to [max_retry_after]
      (beyond it, [None]), else exponential backoff with jitter. *)

  val decode :
    ?retryable:(int -> bool) ->
    ?now:float ->
    headers:(string * string) list ->
    'a op ->
    status:int ->
    string ->
    [ `Ok of 'a | `Retry of error * float option | `Fail of error ]
  (** {!of_http}, and whether a failure is retryable (with the delay the
      server asks for). *)

  val failure : headers:(string * string) list -> status:int -> string -> error
  (** The error for a non-2xx response with this body. *)

  val timed_out : float -> error
end

(** {1 Credentials, logging and settings} *)

module Auth : sig
  val from_env : ?getenv:(string -> string option) -> unit -> auth option
  (** Credentials from environment variables, as Cloudflare's official
      SDKs: [CLOUDFLARE_API_TOKEN]; or [CLOUDFLARE_API_KEY] and
      [CLOUDFLARE_EMAIL]; or [CLOUDFLARE_API_USER_SERVICE_KEY]. [getenv]
      (default [Sys.getenv_opt]) reads them, e.g. a Worker's
      [Cloudflare_worker.var env]. *)
end

(** What the runners report, to a [log] function: requests, responses,
    retries and failures. Headers (credentials) are never reported. *)
module Log : sig
  type event =
    | Request of { meth : string; url : string; attempt : int }  (** About to be sent. *)
    | Response of { meth : string; url : string; attempt : int; status : int; duration : float  (** seconds *) }
    | Retry of { meth : string; url : string; attempt : int; delay : float; error : error }
    | Failure of { meth : string; url : string; attempt : int; error : error }  (** Given up. *)

  val pp : Format.formatter -> event -> unit
  val to_stderr : event -> unit

  val from_env : ?getenv:(string -> string option) -> unit -> (event -> unit) option
  (** [CLOUDFLARE_LOG=debug]: every event, on stderr; [info]: retries and
      failures. *)

  val resolve : (event -> unit) option -> (event -> unit) option
  (** The given logger, or the one {!from_env} gives (computed once). The
      runners use this when no logger is given. *)
end

(** Settings for a runner's client ([Cloudflare_lwt.Client],
    [Cloudflare_eio.Client], [Cloudflare_async.Client]). *)
module Config : sig
  type t = {
    auth : auth;
    base_url : string option;  (** Default: {!val-base_url}. *)
    timeout : float;  (** Per attempt, in seconds (default 60). *)
    retry : Retry.t;
    log : (Log.event -> unit) option;
    user_agent : string option;  (** Prepended to the [User-Agent], e.g. ["my-app/1.2"]. *)
  }

  val make :
    ?base_url:string -> ?timeout:float -> ?retry:Retry.t -> ?log:(Log.event -> unit) -> ?user_agent:string -> auth -> t
  (** Without [log], {!Log.from_env}'s. *)

  val from_env :
    ?getenv:(string -> string option) ->
    ?timeout:float ->
    ?retry:Retry.t ->
    ?log:(Log.event -> unit) ->
    ?user_agent:string ->
    unit ->
    t
  (** The credentials of {!Auth.from_env} (raises [Failure] if there are
      none), the base URL of [CLOUDFLARE_BASE_URL] if set, and the logger
      of [CLOUDFLARE_LOG]. *)
end

(** {1 I/O libraries}

    What code written once for every runner (e.g. the REST implementations
    of the services) needs from an I/O library: [Cloudflare_lwt.Io],
    [Cloudflare_eio.Io] ([type 'a t = 'a], direct style) and
    [Cloudflare_async.Io]. *)

module type IO = sig
  type 'a t

  val return : 'a -> 'a t
  val bind : 'a t -> ('a -> 'b t) -> 'b t
  val map : ('a -> 'b) -> 'a t -> 'b t

  val fail : exn -> 'a t
  (** A failure with this exception. *)

  val catch : (unit -> 'a t) -> (exn -> 'a t) -> 'a t
  (** [catch f h] is [f ()], or [h e] if it fails with [e]. *)
end

(** A runner, as seen by such code: [Cloudflare_lwt.Runner],
    [Cloudflare_eio.Runner], [Cloudflare_async.Runner]. *)
module type RUNNER = sig
  module Io : IO

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...): credentials and
      settings (base URL, timeout, retries, logger, User-Agent). *)

  val run : client -> 'a op -> ('a, error) result Io.t
  (** Run an operation, with the client's settings. *)
end
