(** Runtime support for the generated Cloudflare API bindings.

    Generated operations do not perform any I/O. They return an {!op}: a
    description of the HTTP request and of how to decode the response. A
    runner executes it: {!to_http} gives the HTTP request to send and
    {!of_http} decodes the HTTP response. [Cloudflare_lwt] (native and
    Workers), [Cloudflare_eio] and [Cloudflare_async] are such runners.

    This module is [Openapi_runtime] (what generated code needs) and
    [Openapi_runner] (what the runners share: errors, credentials,
    retries...), with Cloudflare's base URL, response envelopes,
    credentials, settings and logs. *)

include module type of struct
  include Openapi_runtime
end

include module type of struct
  include Openapi_runner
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

(** {1 Credentials} *)

val key : email:string -> key:string -> auth
(** Legacy global API key ([X-Auth-Email], [X-Auth-Key]). *)

val service_key : string -> auth
(** User service key ([X-Auth-User-Service-Key]), accepted by the Origin CA
    certificate operations. *)

module Auth : sig
  val from_env : ?getenv:(string -> string option) -> unit -> auth option
  (** Credentials from environment variables, as Cloudflare's official
      SDKs: [CLOUDFLARE_API_TOKEN]; or [CLOUDFLARE_API_KEY] and
      [CLOUDFLARE_EMAIL]; or [CLOUDFLARE_API_USER_SERVICE_KEY]. [getenv]
      (default [Sys.getenv_opt]) reads them, e.g. a Worker's
      [Cloudflare_worker.var env]. *)
end

(** {1 Transports} *)

val to_http : ?base_url:string -> ?user_agent:string -> auth:auth -> 'a op -> http_request
(** The HTTP request for an operation. [base_url] defaults to {!val-base_url}.
    The [User-Agent] is {!default_user_agent}, after [user_agent] if given
    (an application's name and version), unless the operation sets one. *)

val version : string
(** This library's version (["dev"] outside releases). *)

val default_user_agent : string
(** ["cloudflare-ocaml/VERSION (OCaml VERSION)"]. *)

(** {1 Logging and settings} *)

module Log : sig
  include module type of struct
    include Log
  end

  val to_stderr : event -> unit
  (** On stderr, after [[cloudflare]]. *)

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
  include module type of struct
    include Config
  end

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

module Api : API
(** Cloudflare's API, for the runners ([Cloudflare_lwt] is
    [Openapi_lwt.Make (Cloudflare_runtime.Api)], ...). Its retry rules are
    those of Cloudflare's official SDKs: rate limits (429), 408, 409 and
    5xx are retried, whatever the method. *)
