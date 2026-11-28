(** The signature of the Workers AI instances ([Cloudflare_services_lwt.Ai],
    [Cloudflare_services_eio.Ai], ...). *)

module type S = sig
  include Cloudflare_ai.S

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...). *)

  val v : account_id:string -> client -> t

  (** {1 The generated layer}

      The operations the functions above run, and what is needed to run
      others ([Cloudflare_api_ai]), with the runner's [Client.run]. *)

  val client : t -> client
  val account_id : t -> string

  val model_op : t -> ('a, 'b) Cloudflare_ai.Model.t -> 'a -> 'b Cloudflare_runtime.op
  (** The operation {!run} performs, e.g. to run it with other options. *)

  val text_op : t -> string -> Jsont.json -> string Cloudflare_runtime.op
  (** [text_op ai model input]: any model, with the raw response body
      (e.g. to stream it). *)


  val json_op : t -> string -> Jsont.json -> Jsont.json Cloudflare_runtime.op
  (** {!run_json}'s. *)
end
