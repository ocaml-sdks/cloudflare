(** Run generated Cloudflare API operations with Eio (natively):
    [Openapi_eio], with Cloudflare's base URL, credentials from
    [CLOUDFLARE_API_TOKEN] (or [CLOUDFLARE_API_KEY] and [CLOUDFLARE_EMAIL],
    or [CLOUDFLARE_API_USER_SERVICE_KEY]) and [CLOUDFLARE_BASE_URL]
    ({!Client.from_env}), logs from [CLOUDFLARE_LOG], and its
    [User-Agent] ({!module-Cloudflare_runtime.Api}). *)

include Openapi_eio.S
