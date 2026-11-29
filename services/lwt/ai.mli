(** Workers AI through the Cloudflare REST API, with Lwt
    ([POST /accounts/{account_id}/ai/run/{model}]), anywhere
    [Cloudflare_lwt] runs. The API token needs the "Workers AI Read"
    permission. For Eio and Async: [Cloudflare_services_eio.Ai],
    [Cloudflare_services_async.Ai]. *)

include Cloudflare_services_rest.Ai.S with module Io = Cloudflare_lwt.Io and type client := Cloudflare_lwt.Client.t
(** [v] takes e.g. [Cloudflare_lwt.Client.from_env ()]. *)

val stream_text :
  t -> string -> Cloudflare_ai.Text_generation.input -> (string Lwt_stream.t * (unit -> unit)) Lwt.t
(** [stream_text ai model input]: the generated text, chunk by chunk, as
    the model produces it (the response body is read as it arrives), and a
    function to stop it early (it closes the download, see
    [Cloudflare_lwt.download]); otherwise read it to the end. *)
