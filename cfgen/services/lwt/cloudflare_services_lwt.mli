(** The services over the Cloudflare REST API, with Lwt ([Cloudflare_lwt]):
    natively and in Workers. Each [v] takes a {!Cloudflare_lwt.Client.t},
    e.g. [Kv.v ~account_id ~namespace_id (Cloudflare_lwt.Client.from_env ())].
    The [Io] of each is [Cloudflare_lwt.Io], so code written against the
    service interfaces ([Cloudflare_kv.S], ...) runs with them. Failures are
    Lwt failures with {!Cloudflare_runtime.Error}.

    The same services with Eio and Async: [Cloudflare_services_eio],
    [Cloudflare_services_async]; over Worker bindings:
    [Cloudflare_worker.Kv], .... *)

module Kv = Kv
module R2 = R2
module D1 = D1
module Queues = Queues
module Ai = Ai
