(** Workers AI through an AI binding, inside a Worker (js_of_ocaml or
    wasm_of_ocaml). *)

include Cloudflare_ai.S

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "AI"] is the binding named [AI] in the Worker's
    environment. *)
