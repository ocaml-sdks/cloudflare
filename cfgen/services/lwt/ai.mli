(** Workers AI through the Cloudflare REST API, with Lwt
    ([POST /accounts/{account_id}/ai/run/{model}]), anywhere
    [Cloudflare_lwt] runs. The API token needs the "Workers AI Read"
    permission. For Eio and Async: [Cloudflare_services_eio.Ai],
    [Cloudflare_services_async.Ai]. *)

include Cloudflare_ai.S with module Io = Cloudflare_lwt.Io

val v : account_id:string -> Cloudflare_lwt.Client.t -> t
(** E.g. [v ~account_id ... (Cloudflare_lwt.Client.from_env ())]. *)

val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op
(** The operation {!run} performs, e.g. to run it with other options
    ([Cloudflare_lwt.run ~retry]). *)

val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> string Lwt_stream.t Lwt.t
(** [stream_text ai model input]: the generated text, chunk by chunk, as
    the model produces it (the response body is read as it arrives). *)
