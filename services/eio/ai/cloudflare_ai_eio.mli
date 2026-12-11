(** Workers AI over the REST API, with Eio, natively. [Cloudflare_ai_lwt]
    and [Cloudflare_ai_async] are the same with Lwt and Async. It
    implements {!Cloudflare_ai.module-type-S}, so code written against
    that interface runs with it. A call that fails raises
    {!Cloudflare_runtime.Error}. The API token needs the Workers AI Read
    permission. *)

(** [v] takes a client such as [Cloudflare_eio.Client.from_env conn],
    where [conn] comes from [Cloudflare_eio.make]. *)
include
  Cloudflare_services_rest.Ai.S
    with module Io = Cloudflare_eio.Io
     and type client := Cloudflare_eio.Client.t

val stream_text :
  t -> string -> Cloudflare_ai.Text_generation.input -> (string -> unit) -> unit
(** [stream_text ai name input f] runs the text generation model [name]
    on [input], and calls [f] on each piece of the text as the model
    produces it. It returns at the end of the text. *)
