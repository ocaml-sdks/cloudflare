(** Workers KV over the REST API, for any runner (needs an API token with
    "Workers KV Storage" permissions). *)

(** What every instance gives ([Cloudflare_services_lwt.Kv],
    [Cloudflare_services_eio.Kv], ...). *)
module type S = Kv_intf.S

module Make (R : Cloudflare_runtime.RUNNER) : S with module Io = R.Io and type client = R.client
