(** Workers KV through a KV binding, inside a Worker (js_of_ocaml or
    wasm_of_ocaml). *)

include Cloudflare_kv.Ext with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "MY_KV"] is the binding named [MY_KV] in the Worker's
    environment. *)
