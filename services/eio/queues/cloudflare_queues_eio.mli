(** Queues, as a producer and a pull consumer, over the REST API, with
    Eio, natively. [Cloudflare_queues_lwt] and [Cloudflare_queues_async]
    are the same with Lwt and Async. It implements
    {!Cloudflare_queues.module-type-Producer}, so code written against
    that interface runs with it. A call that fails raises
    {!Cloudflare_runtime.Error}. The Queues Write permission of an API
    token covers every call. *)

(** [v] takes a client such as [Cloudflare_eio.Client.from_env conn],
    where [conn] comes from [Cloudflare_eio.make]. *)
include
  Cloudflare_services_rest.Queues.S
    with module Io = Cloudflare_eio.Io
     and type client := Cloudflare_eio.Client.t
