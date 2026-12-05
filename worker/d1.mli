(** D1 through a D1 binding, in a Worker.

    {b D1} is Cloudflare's SQL database, built on SQLite. Rows are decoded
    with jsont codecs. This module implements [Cloudflare_d1.S], which
    [Cloudflare_services_lwt.D1] also implements over the REST API, so
    code written against that interface runs in a Worker and natively.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    has examples. *)

include Cloudflare_d1.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "DB"] is the database bound as [DB] in the Worker's
    environment. Nothing is checked until the first call. *)
