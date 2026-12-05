(** KV, R2, D1, Queues and Workers AI over Cloudflare's REST API, with
    Lwt, wherever [Cloudflare_lwt] runs: natively and in Workers.

    Each module implements the interface of its service, such as
    {!Cloudflare_kv.module-type-S}, with [Io] being [Cloudflare_lwt.Io], so
    code written against those interfaces runs with these modules. Each
    reaches its service with a [Cloudflare_lwt.Client.t], which holds the
    credentials and settings of the requests:
    [Kv.v ~account_id ~namespace_id (Cloudflare_lwt.Client.from_env ())] is
    a KV namespace.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how to use them.

    A call that fails makes its promise fail with
    {!Cloudflare_runtime.Error}. [Cloudflare_services_eio] and
    [Cloudflare_services_async] have the same modules for Eio and Async.
    Inside a Worker, the bindings of [Cloudflare_worker], such as
    [Cloudflare_worker.Kv], implement the same interfaces. *)

module Kv = Kv
(** Workers KV. *)

module R2 = R2
(** R2 object storage. *)

module D1 = D1
(** D1 databases. *)

module Queues = Queues
(** Queues: sending messages, and pulling them. *)

module Ai = Ai
(** Workers AI. *)
