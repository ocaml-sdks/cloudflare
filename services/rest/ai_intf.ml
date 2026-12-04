(** What every REST implementation of Workers AI gives:
    [Cloudflare_services_lwt.Ai], [Cloudflare_services_eio.Ai],
    [Cloudflare_services_async.Ai] and [Cloudflare_worker_eio.Rest.Ai].

    A model runs with [POST /accounts/{account_id}/ai/run/{model}]. A
    model name with an empty, ["."] or [".."] part between its slashes
    fails with [Invalid_argument]. *)

module type S = sig
  include Cloudflare_ai.S

  type client
  (** The runner's client, such as a [Cloudflare_lwt.Client.t], with the
      credentials and settings of the requests. *)

  val v : account_id:string -> client -> t
  (** [v ~account_id client] runs models for the account [account_id],
      with [client]. *)

  (** {1 The generated operations}

      The functions above run operations, which these functions give, so
      that you can change them before running them with the runner's
      [Client.run], or stream their response with [Client.download]. The
      generated REST API has the other operations of Workers AI, in
      [Cloudflare_api_ai]. *)

  val client : t -> client
  (** The client that {!v} was given. *)

  val account_id : t -> string
  (** The account's identifier. *)

  val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op
  (** [model_op ai model input] runs [model] on [input], as {!run} does. *)

  val text_op : t -> string -> Jsont.json -> string Cloudflare_runtime.op
  (** [text_op ai name input] runs the model [name] on [input], and returns
      the response body as it is, as {!run_bytes} does. The [stream_text]
      functions stream its response. *)


  val json_op : t -> string -> Jsont.json -> Jsont.json Cloudflare_runtime.op
  (** [json_op ai name input] runs the model [name] on [input], as
      {!run_json} does. *)
end
