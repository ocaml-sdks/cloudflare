(** Workers AI over the REST API ([POST /accounts/{account_id}/ai/run/{model}];
    API token with "Workers AI Read"), for any runner. *)

module Make (R : Cloudflare_runtime.RUNNER) : sig
  include Cloudflare_ai.S with module Io = R.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> R.client -> t

  val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op
  (** The operation {!run} performs, e.g. to run it with other options. *)

  val text_op : t -> string -> Jsont.json -> string Cloudflare_runtime.op
  (** [text_op ai model input]: any model, with the raw response body
      (e.g. to stream it). *)

  val base_url : t -> string option
  val auth : t -> Cloudflare_runtime.auth
  val client : t -> R.client
end
