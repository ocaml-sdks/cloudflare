(** Workers AI through an AI binding, inside a Worker (js_of_ocaml or
    wasm_of_ocaml). *)

include Cloudflare_ai.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "AI"] is the binding named [AI] in the Worker's
    environment. *)

val stream_text :
  t -> string -> Cloudflare_ai.Text_generation.input -> (string Lwt_stream.t * (unit -> unit)) Lwt.t
(** [stream_text ai model input]: the generated text, chunk by chunk, as
    the model produces it, and a function to stop it early (it cancels the
    model's stream). *)
