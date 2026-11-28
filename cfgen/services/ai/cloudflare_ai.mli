(** Workers AI, with one interface for both ways of reaching it:
    [Ai_binding] (cloudflare-worker.ai), over an AI binding inside a
    Worker, and [Ai_rest] (cloudflare-services.ai.rest), over the
    Cloudflare REST API, anywhere.

    Each model has its own input and output schemas (see the
    {{:https://developers.cloudflare.com/workers-ai/models/} model
    catalog}). A {!Model.t} gives them as jsont codecs; {!Text_generation}
    and {!Embeddings} cover common tasks, and {!S.run_json} takes and
    returns any JSON value.

    Calls run on Cloudflare's GPUs and are billed (in "neurons"), also from
    [wrangler dev]. Failures are failures of [Io] with exception
    {!Cloudflare_runtime.Error}. *)

module Model : sig
  type ('a, 'b) t

  val v : string -> 'a Jsont.t -> 'b Jsont.t -> ('a, 'b) t
  (** [v name input output], e.g. [v "@cf/baai/bge-small-en-v1.5" ...]. *)

  val name : ('a, 'b) t -> string
  val input : ('a, 'b) t -> 'a Jsont.t
  val output : ('a, 'b) t -> 'b Jsont.t
end

(** Text generation (chat) models, e.g. ["@cf/ibm-granite/granite-4.0-h-micro"]. *)
module Text_generation : sig
  type message = { role : string;  (** ["system"], ["user"] or ["assistant"] *) content : string }

  type input = {
    messages : message list;
    max_tokens : int option;  (** Default: 256 for most models. *)
    temperature : float option;
    seed : int option;
  }

  val input : ?max_tokens:int -> ?temperature:float -> ?seed:int -> message list -> input

  type usage = { prompt_tokens : float; completion_tokens : float; total_tokens : float }
  type output = { response : string; usage : usage option }
  (** Decoded from both output shapes: [{"response": ...}] (older models)
      and OpenAI's chat completions, [{"choices": [{"message": {"content":
      ...}}]}] (newer ones). *)

  val input_jsont : input Jsont.t
  val output_jsont : output Jsont.t
  val model : string -> (input, output) Model.t
end

(** Text embedding models, e.g. ["@cf/baai/bge-small-en-v1.5"]. *)
module Embeddings : sig
  type output = { shape : int list; data : float list list  (** One vector per text. *) }

  val output_jsont : output Jsont.t
  val model : string -> (string list, output) Model.t
  (** The input is the texts to embed. *)
end

module type S = sig
  module Io : Cloudflare_runtime.IO
  (** E.g. [Cloudflare_lwt.Io] for the Lwt implementations. *)

  type t

  val run : t -> ('a, 'b) Model.t -> 'a -> 'b Io.t

  val run_json : t -> string -> Jsont.json -> Jsont.json Io.t
  (** [run_json ai model input]: any model, with JSON input and output. *)

  val run_bytes : t -> string -> Jsont.json -> string Io.t
  (** For models whose output is binary (e.g. images from
      ["@cf/stabilityai/stable-diffusion-xl-base-1.0"]). *)
end
