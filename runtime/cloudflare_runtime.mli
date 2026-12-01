(** Runtime support for the generated Cloudflare API bindings.

    Generated operations do not perform any I/O. They return an {!op}: a
    description of the HTTP request and of how to decode the response. A
    runner executes it: {!to_http} gives the HTTP request to send and
    {!of_http} decodes the HTTP response. [Cloudflare_lwt] (native and
    Workers), [Cloudflare_eio] and [Cloudflare_async] are such runners. *)

include module type of struct
  include Openapi_runtime
end

val base_url : string
(** [https://api.cloudflare.com/client/v4] *)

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

val page_jsont : 'a Jsont.t -> 'a page Jsont.t

(** {1 Errors} *)

type message = {
  code : int;
  message : string;
  documentation_url : string option;
}

type error =
  | Api of { status : int; errors : message list; messages : message list }
      (** The API answered with an error (non-2xx status). *)
  | Status of { status : int; kind : string option; message : string; body : string }
      (** The API answered with an error status and an error body of another
          general form: [{"error": {"type": kind, "message": message}}]
          (Anthropic's, among others), [{"error": message}] or
          [{"message": message}]. [body] is its start (at most 64 KiB). *)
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
  | Headers of (string * string) list
      (** Credentials as request headers, for other APIs run with the same
          runners: e.g. Anthropic's
          [[("x-api-key", key); ("anthropic-version", "2023-06-01")]]. *)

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
