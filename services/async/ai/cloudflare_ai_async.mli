(** Workers AI over the REST API, with Async, natively.
    [Cloudflare_ai_lwt] and [Cloudflare_ai_eio] are the same with Lwt and
    Eio. It implements {!Cloudflare_ai.module-type-S}, so code written
    against that interface runs with it. A call that fails raises
    {!Cloudflare_runtime.Error} to the current monitor. The API token
    needs the Workers AI Read permission. *)

open Async_kernel

(** [v] takes a client such as [Cloudflare_async.Client.from_env ()]. *)
include
  Cloudflare_services_rest.Ai.S
    with module Io = Cloudflare_async.Io
     and type client := Cloudflare_async.Client.t

val stream_text :
  t ->
  string ->
  Cloudflare_ai.Text_generation.input ->
  string Pipe.Reader.t Deferred.t
(** [stream_text ai name input] runs the text generation model [name] on
    [input], and gives the text as the model produces it, piece by
    piece, in a pipe. Closing the pipe stops the transfer. A transfer
    that breaks off closes the pipe, and raises
    {!Cloudflare_runtime.Error} to the current monitor. *)
