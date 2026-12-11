(** D1 over the REST API, with Lwt, wherever [Cloudflare_lwt] runs:
    natively and in Workers. [Cloudflare_d1_eio] and [Cloudflare_d1_async]
    are the same with Eio and Async. It implements
    {!Cloudflare_d1.module-type-S}, so code written against that interface
    runs with it. A call that fails makes its promise fail with
    {!Cloudflare_runtime.Error}. The D1 Write permission of an API token
    covers every call. *)

(** [v] takes a client such as [Cloudflare_lwt.Client.from_env ()]. *)
include
  Cloudflare_services_rest.D1.S
    with module Io = Cloudflare_lwt.Io
     and type client := Cloudflare_lwt.Client.t
