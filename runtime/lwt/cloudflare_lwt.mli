(** Run generated Cloudflare API operations with Lwt: [Openapi_lwt], with
    Cloudflare's base URL, credentials from [CLOUDFLARE_API_TOKEN] (or
    [CLOUDFLARE_API_KEY] and [CLOUDFLARE_EMAIL], or
    [CLOUDFLARE_API_USER_SERVICE_KEY]) and [CLOUDFLARE_BASE_URL]
    ({!Client.from_env}), logs from [CLOUDFLARE_LOG], and its
    [User-Agent] ({!Cloudflare_runtime.module-Api}).

    The same API works natively (link with [openapi-lwt-curl] or
    [openapi-lwt-cohttp]) and in a Worker or browser compiled with
    js_of_ocaml or wasm_of_ocaml (link with [openapi-lwt-js]). Failures are
    Lwt failures with exception {!Error}, also raised by Worker binding
    calls that fail. *)

include Openapi_lwt.S
