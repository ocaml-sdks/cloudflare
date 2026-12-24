(** What the generated Cloudflare API bindings and their runners share.

    A function of the generated bindings, such as
    [Cloudflare_api_zones.list], sends nothing: it returns an {b operation}
    ({!op}), a value that describes the HTTP request and how to decode its
    response. A {b runner} sends it: [Cloudflare_lwt], [Cloudflare_eio] or
    [Cloudflare_async], one for each I/O library.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/rest_api.html}The
    REST API} shows how to use them.

    This module is openapi-gen's [Openapi_runtime], what generated code
    needs, and [Openapi_runner], what the runners share, with Cloudflare's
    settings: its base URL, its response envelope, its credentials, its
    logs and its retry rules. Programs use it mostly for credentials, such
    as [Token] and {!key}, for the {!exception-Error} that failed requests
    raise, and for the types of pages ({!type-page}) and retry policies
    ([Retry]). *)

(** {1 Operations, errors, credentials and retries}

    [Openapi_runtime]: operations, request bodies, pages, and the codecs
    that generated code uses. *)

include module type of struct
  include Openapi_runtime
end

(** [Openapi_runner]: the {!exception-Error} that the runners raise, the
    credentials they send ({!auth}), and how they retry, follow redirects
    and log. *)

include module type of struct
  include Openapi_runner
end

val base_url : string
(** Cloudflare's base URL, [https://api.cloudflare.com/client/v4], which
    the paths of the operations are relative to. *)

(** {1 Response envelopes}

    Cloudflare wraps its responses in an envelope, such as
    [{"success": true, "errors": [], "messages": [], "result": ...}], with
    a [result_info] member for paginated lists. Generated operations decode
    the envelope with these codecs and return the [result] only. You need
    them only to write an operation by hand. *)

val result_jsont : ?zero:'a -> 'a Jsont.t -> 'a Jsont.t
(** [result_jsont codec] decodes the [result] member of an envelope with
    [codec], and ignores the other members. With [zero], a [result] that
    is [null] or absent decodes to [zero]. *)

val unit_result_jsont : unit Jsont.t
(** Decodes any envelope to [()], for operations whose [result] is of no
    use. *)

val page_jsont : 'a Jsont.t -> 'a page Jsont.t
(** [page_jsont item] decodes a page of a list: the items of [result],
    each decoded with [item], and what [result_info] says about the list.
    A [result] that is [null] or absent is an empty page. Cloudflare's
    operations give the next page's cursor in different places: it is
    taken from [result_info]'s [cursor], [cursors.after], [next_cursor] or
    [next_page_token], the first that is set. *)

(** {1 Credentials}

    Cloudflare takes three kinds of credentials. An API token is
    [Token token], a case of {!auth}. The other two are made here. *)

val key : email:string -> key:string -> auth
(** [key ~email ~key] is the legacy global API key [key] of the user whose
    email is [email], sent in the [X-Auth-Email] and [X-Auth-Key]
    headers. An API token is safer, since its permissions can be
    restricted. *)

val service_key : string -> auth
(** [service_key k] is the user service key [k], sent in the
    [X-Auth-User-Service-Key] header. Only the Origin CA certificate
    operations accept it. *)

(** Credentials from the environment. *)
module Auth : sig
  val from_env : ?getenv:(string -> string option) -> unit -> auth option
  (** [from_env ()] reads the credentials from the environment variables
      that Cloudflare's official SDKs read, in this order of preference:
      an API token in [CLOUDFLARE_API_TOKEN]; a global API key in
      [CLOUDFLARE_API_KEY], with its email in [CLOUDFLARE_EMAIL]; a user
      service key in [CLOUDFLARE_API_USER_SERVICE_KEY]. A blank variable
      counts as unset, and spaces around a value are removed. It is [None]
      when no credentials are set.

      [getenv] reads the variables, by default with [Sys.getenv_opt]. In a
      Worker, pass [Cloudflare_worker.var env] to read the Worker's
      variables and secrets. *)
end

(** {1 Requests} *)

val to_http :
  ?base_url:string -> ?user_agent:string -> auth:auth -> 'a op -> http_request
(** [to_http ~auth op] is the HTTP request of the operation [op], with the
    credentials [auth], as [Openapi_runner.to_http] makes it. The base URL
    is [base_url], by default Cloudflare's ({!val-base_url}). The
    [User-Agent] is [user_agent], an application's name and version, if
    given, followed by {!default_user_agent}, unless the operation sets
    its own. The runners use this function. You need it only to send an
    operation with an HTTP client of your own. *)

val version : string
(** The version of this library, or ["dev"] outside releases. *)

val default_user_agent : string
(** This library's part of the [User-Agent]:
    ["cloudflare-ocaml/VERSION (OCaml VERSION)"]. *)

(** {1 Logs and settings} *)

(** The runners' logs, as [Openapi_runner.Log] describes them, turned on by
    [CLOUDFLARE_LOG]. *)
module Log : sig
  include module type of struct
    include Log
  end

  val to_stderr : event -> unit
  (** [to_stderr e] prints the event [e] on stderr, on one line that starts
      with [[cloudflare]]. *)

  val from_env :
    ?getenv:(string -> string option) -> unit -> (event -> unit) option
  (** [from_env ()] is the logger that [CLOUDFLARE_LOG] asks for. With
      [debug], it prints every event on stderr ({!to_stderr}); with
      [info], only retries and failures. Otherwise, there is no logger.
      [getenv] reads the variable, by default with [Sys.getenv_opt]. *)

  val resolve : (event -> unit) option -> (event -> unit) option
  (** [resolve log] is [log] when it is a logger, and otherwise the logger
      that {!from_env} gives. [CLOUDFLARE_LOG] is read once, the first time
      it is needed. The runners call this function when they are given no
      logger. *)
end

(** The settings of a runner's client: [Cloudflare_lwt.Client],
    [Cloudflare_eio.Client] or [Cloudflare_async.Client]. Their [make] and
    [from_env] functions call these ones. *)
module Config : sig
  include module type of struct
    include Config
  end

  val make :
    ?base_url:string ->
    ?timeout:float ->
    ?retry:Retry.t ->
    ?log:(Log.event -> unit) ->
    ?user_agent:string ->
    ?allow_http:bool ->
    auth ->
    t
  (** [make auth] is the settings with the credentials [auth] and the
      values given. Without [log], the logger is the one that
      [CLOUDFLARE_LOG] asks for ({!Log.resolve}). [allow_http] lets
      requests go in plain http to any host, such as a mock server on
      another machine, rather than only to this one and its local link. *)

  val from_env :
    ?getenv:(string -> string option) ->
    ?timeout:float ->
    ?retry:Retry.t ->
    ?log:(Log.event -> unit) ->
    ?user_agent:string ->
    unit ->
    t
  (** [from_env ()] is the settings that environment variables give: the
      credentials of {!Auth.from_env}; the base URL in
      [CLOUDFLARE_BASE_URL], if it is set, to send the requests to a mock
      server for instance; and, without [log], the logger that
      [CLOUDFLARE_LOG] asks for. The timeout is 60 s and the retry policy
      is [Retry.default], unless given. [getenv] reads the variables, by
      default with [Sys.getenv_opt].

      Raises [Failure] when no credentials are set. *)
end

(** {1 Cloudflare's API, for the runners} *)

module Api : API
(** What the runners know of Cloudflare's API: [Cloudflare_lwt] is
    [Openapi_lwt.Make (Cloudflare_runtime.Api)], and likewise with Eio and
    Async. Its base URL is {!val-base_url}: [CLOUDFLARE_BASE_URL] applies
    only to the clients that [Client.from_env] makes. Its logger is the one
    that [CLOUDFLARE_LOG] asks for.

    It retries as Cloudflare's official SDKs do: after a network error, a
    timeout, a rate limit (429), or a 408, 409 or 5xx status, whatever the
    method, [POST] included. A request that must not be performed twice,
    such as a D1 [INSERT], needs [with_idempotent false]. A successful (2xx)
    response of the GraphQL Analytics API whose error has the code
    [budget] is a rate limit too. It does not pace requests. *)
