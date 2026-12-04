(** Workers AI: one interface to run models, implemented through a
    Worker's binding and through the REST API.

    A Worker runs models through its AI binding, [Cloudflare_worker.Ai],
    and any program through the REST API, with [Cloudflare_services_lwt.Ai],
    [Cloudflare_services_eio.Ai] or [Cloudflare_services_async.Ai]. Each
    implements {!module-type:S}, so code written against {!module-type:S}
    runs with any of them.
    {{:https://github.com/ocaml-sdks/cloudflare/blob/main/doc/services.md}Services}
    shows how.

    Each model takes and returns JSON values of its own shape, which
    Cloudflare's {{:https://developers.cloudflare.com/workers-ai/models/}model
    catalog} describes. A {!Model.t} names a model and gives the jsont
    codecs of its input and output. {!Text_generation} and {!Embeddings}
    describe the common kinds of models, and {!S.run_json} runs any model
    with JSON values.

    Models run on Cloudflare's GPUs, and every call is billed, even from
    [wrangler dev], where the binding still reaches Cloudflare.

    A call that fails is a failure of the implementation's [Io], with
    {!Cloudflare_runtime.Error}. *)

(** Models, with the codecs of their input and output. *)
module Model : sig
  type ('a, 'b) t
  (** A model that takes an ['a] and returns a ['b]. *)

  val v : string -> 'a Jsont.t -> 'b Jsont.t -> ('a, 'b) t
  (** [v name input output] is the model [name], such as
      ["@cf/baai/bge-small-en-v1.5"], whose input and output the codecs
      [input] and [output] encode and decode. *)

  val name : ('a, 'b) t -> string
  (** The model's name. *)

  val input : ('a, 'b) t -> 'a Jsont.t
  (** The codec of the model's input. *)

  val output : ('a, 'b) t -> 'b Jsont.t
  (** The codec of the model's output. *)
end

(** Text generation models, which answer a conversation, such as
    ["@cf/ibm-granite/granite-4.0-h-micro"]. *)
module Text_generation : sig
  type message = {
    role : string;  (** Who speaks: ["system"], ["user"] or ["assistant"]. *)
    content : string  (** What is said. *)
  }
  (** A message of the conversation. *)

  type input = {
    messages : message list;  (** The conversation so far, in order. *)
    max_tokens : int option;
        (** The largest number of tokens to generate. Most models default
            to 256. *)
    temperature : float option;  (** How random the answer is. Higher values give more varied answers. *)
    seed : int option;  (** A seed, for answers that can be reproduced. *)
  }
  (** What the model is asked. *)

  val input : ?max_tokens:int -> ?temperature:float -> ?seed:int -> message list -> input
  (** [input messages] is the input with the conversation [messages] and
      the values given. *)

  type usage = { prompt_tokens : float; completion_tokens : float; total_tokens : float }
  (** How many tokens the input, the answer and both together counted. A
      number that the model does not give is 0. *)

  type output = { response : string; usage : usage option }
  (** The model's answer. Models answer in two formats, and both decode
      to this record: older models with [{"response": ...}], newer ones
      with OpenAI's chat completions,
      [{"choices": [{"message": {"content": ...}}]}]. *)

  val input_jsont : input Jsont.t
  (** The codec of {!type-input}. *)

  val output_jsont : output Jsont.t
  (** The codec of {!type-output}, which decodes both formats and encodes
      the first. *)

  val model : string -> (input, output) Model.t
  (** [model name] is the text generation model [name]. *)
end

(** Text embedding models, which turn texts into vectors, such as
    ["@cf/baai/bge-small-en-v1.5"]. *)
module Embeddings : sig
  type output = {
    shape : int list;  (** The dimensions of [data]: the number of vectors, then their size. *)
    data : float list list  (** One vector for each text, in order. *)
  }
  (** The model's answer. *)

  val output_jsont : output Jsont.t
  (** The codec of {!type-output}. *)

  val model : string -> (string list, output) Model.t
  (** [model name] is the embedding model [name], whose input is the list
      of texts to embed. *)
end

(** Text generation as the model produces it, which the [stream_text]
    functions of the implementations use. The model sends its output as
    server-sent events, which a {!Text_stream.type-parser} turns into
    pieces of text. You need this module only to stream with an
    implementation of your own. *)
module Text_stream : sig
  val input : Text_generation.input -> Jsont.json
  (** [input i] is the input [i] as JSON, with [stream: true], which asks
      the model for events. *)

  type parser
  (** The state of a stream being read. *)

  val parser : unit -> parser
  (** A parser for a new stream. *)

  val feed : parser -> string -> string list
  (** [feed p bytes] reads the next bytes of the stream, and returns the
      pieces of text of the events they complete. It reads events in both
      formats: [{"response": ...}], and OpenAI's
      [{"choices": [{"delta": {"content": ...}}]}]. The event [[DONE]]
      ends the stream, and the parser then ignores what follows. *)

  val finish : parser -> string list
  (** [finish p] returns the text of the last event, when the stream ends
      without the blank line that ends an event. Call it once the stream
      is over. *)
end

(** {1 The interface} *)

(** What every implementation gives. *)
module type S = sig
  module Io : Cloudflare_runtime.IO
  (** The implementation's I/O library, such as [Cloudflare_lwt.Io] for
      the Lwt implementations. Code that uses only [Io] works with any
      implementation. *)

  type t
  (** Access to Workers AI: a binding, or an account over the REST API. *)

  val run : t -> ('a, 'b) Model.t -> 'a -> 'b Io.t
  (** [run ai model input] runs [model] on [input], and decodes its
      output. *)

  val run_json : t -> string -> Jsont.json -> Jsont.json Io.t
  (** [run_json ai name input] runs the model [name], of any kind, on the
      JSON value [input], and returns its JSON output. *)

  val run_bytes : t -> string -> Jsont.json -> string Io.t
  (** [run_bytes ai name input] runs the model [name], whose output is
      binary, such as the MP3 audio of the text-to-speech model
      ["@cf/deepgram/aura-1"], and returns that output. *)
end
