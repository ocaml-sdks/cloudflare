(** Workers AI over the REST API, with Lwt, wherever [Cloudflare_lwt]
    runs: natively and in Workers. [Cloudflare_ai_eio] and
    [Cloudflare_ai_async] are the same with Eio and Async. It implements
    {!Cloudflare_ai.module-type-S}, so code written against that interface
    runs with it. A call that fails makes its promise fail with
    {!Cloudflare_runtime.Error}. The API token needs the Workers AI Read
    permission. *)

(** [v] takes a client such as [Cloudflare_lwt.Client.from_env ()]. *)
include
  Cloudflare_services_rest.Ai.S
    with module Io = Cloudflare_lwt.Io
     and type client := Cloudflare_lwt.Client.t

val stream_text :
  t ->
  string ->
  Cloudflare_ai.Text_generation.input ->
  (string Lwt_stream.t * (unit -> unit)) Lwt.t
(** [stream_text ai name input] runs the text generation model [name] on
    [input], and gives the text as the model produces it, piece by piece,
    with a function that stops the transfer. Read the stream to the end,
    or call that function to give up on it. *)
