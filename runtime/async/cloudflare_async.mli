(** Send Cloudflare API operations with Async.

    This is the runner of [Openapi_async], made for Cloudflare's API
    ({!Cloudflare_runtime.module-Api}): its functions return Async
    deferreds, it sends requests with libcurl, and [Openapi_async.S]
    documents its functions. What Cloudflare adds is its base URL, its
    retry rules, which retry every method, its [User-Agent], and its
    environment variables. {!Client.from_env} reads the credentials in
    [CLOUDFLARE_API_TOKEN], or another of the variables that
    {!Cloudflare_runtime.Auth.from_env} lists, and the base URL in
    [CLOUDFLARE_BASE_URL]. [CLOUDFLARE_LOG] turns on logs.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/rest_api.html#async}The
    REST API} shows how to use it.

    A request that fails raises {!Error}, which is
    {!Cloudflare_runtime.exception-Error}, to the current monitor: catch
    it with [Async.Monitor.try_with ~extract_exn:true]. *)

include Openapi_async.S
