(** Send Cloudflare API operations with Lwt.

    This is the runner of [Openapi_lwt], made for Cloudflare's API
    ({!Cloudflare_runtime.module-Api}): its functions return Lwt promises,
    and [Openapi_lwt.S] documents them. What Cloudflare adds is its base
    URL, its retry rules, which retry every method, its [User-Agent], and
    its environment variables. {!Client.from_env} reads the credentials in
    [CLOUDFLARE_API_TOKEN], or another of the variables that
    {!Cloudflare_runtime.Auth.from_env} lists, and the base URL in
    [CLOUDFLARE_BASE_URL]. [CLOUDFLARE_LOG] turns on logs.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/rest_api.html}The
    REST API} shows how to use it.

    The same code runs natively and in a Worker or a browser. Natively,
    the requests go through httpc, openapi-lwt's default backend, unless
    the program links another one, [openapi-lwt-curl] or
    [openapi-lwt-cohttp]. Compiled with js_of_ocaml or wasm_of_ocaml, the
    program links [openapi-lwt-js], which uses [fetch].

    A request that fails makes its promise fail with {!Error}, which is
    {!Cloudflare_runtime.exception-Error}. The Worker bindings of
    [cloudflare-worker] fail with it too. *)

include Openapi_lwt.S
