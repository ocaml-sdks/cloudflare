(** D1 over the REST API, with Async, natively. [Cloudflare_d1_lwt] and
    [Cloudflare_d1_eio] are the same with Lwt and Eio. It implements
    {!Cloudflare_d1.module-type-S}, so code written against that interface
    runs with it. A call that fails raises {!Cloudflare_runtime.Error} to
    the current monitor. The D1 Write permission of an API token covers
    every call. *)

(** [v] takes a client such as [Cloudflare_async.Client.from_env ()]. *)
include
  Cloudflare_services_rest.D1.S
    with module Io = Cloudflare_async.Io
     and type client := Cloudflare_async.Client.t
