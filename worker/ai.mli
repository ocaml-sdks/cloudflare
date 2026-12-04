(** Workers AI through an AI binding, in a Worker.

    {b Workers AI} runs AI models on Cloudflare's GPUs: text generation,
    embeddings, speech and others. This module implements
    [Cloudflare_ai.S], which [Cloudflare_services_lwt.Ai] also implements
    over the REST API, so code written against that interface runs in a
    Worker and natively. Calls are billed, also from [wrangler dev]. *)

include Cloudflare_ai.S with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "AI"] is the AI binding named [AI] in the Worker's
    environment. Nothing is checked until the first call. *)

val stream_text :
  t -> string -> Cloudflare_ai.Text_generation.input -> (string Lwt_stream.t * (unit -> unit)) Lwt.t
(** [stream_text ai model input] runs the text generation model [model]
    and returns the text as the model produces it, chunk by chunk, so that
    it can be passed on before the model finishes. It also returns a
    function that stops the generation early. The promise fails with
    [Cloudflare_lwt.Error] if the model does not stream its output. *)
