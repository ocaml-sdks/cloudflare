(** Workers KV over the REST API, with Async, natively.
    [Cloudflare_kv_lwt] and [Cloudflare_kv_eio] are the same with Lwt and
    Eio. It implements {!Cloudflare_kv.module-type-S}, so code written
    against that interface runs with it. A call that fails raises
    {!Cloudflare_runtime.Error} to the current monitor. The Workers KV
    Storage Write permission of an API token covers every call. *)

(** [v] takes a client such as [Cloudflare_async.Client.from_env ()]. *)
include
  Cloudflare_services_rest.Kv.S
    with module Io = Cloudflare_async.Io
     and type client := Cloudflare_async.Client.t
