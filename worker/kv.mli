(** Workers KV through a KV binding, in a Worker.

    {b Workers KV} is a key-value store, replicated across Cloudflare's
    data centres and meant for data that is read often and written rarely:
    a write can take a minute or more to be visible in other data
    centres. Values are
    byte strings. This module implements [Cloudflare_kv.Ext], which
    [Cloudflare_services_lwt.Kv] also implements over the REST API, so
    code written against that interface runs in a Worker and natively.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    has examples. *)

include Cloudflare_kv.Ext with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "MY_KV"] is the KV namespace bound as [MY_KV] in the
    Worker's environment. Nothing is checked until the first call. *)
