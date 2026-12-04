(** What every REST implementation of R2 gives: [Cloudflare_services_lwt.R2],
    [Cloudflare_services_eio.R2], [Cloudflare_services_async.R2] and
    [Cloudflare_worker_eio.Rest.R2].

    The REST API has no request for what R2 knows of an object, so
    {!S.head} lists the objects whose keys start with the key. *)

module type S = sig
  include Cloudflare_r2.S

  type client
  (** The runner's client, such as a [Cloudflare_lwt.Client.t], with the
      credentials and settings of the requests. *)

  val v : account_id:string -> bucket:string -> client -> t
  (** [v ~account_id ~bucket client] is the bucket named [bucket] of the
      account [account_id], reached with [client]. A bucket that does not
      exist makes every call fail, rather than look empty. *)

  (** {1 The generated operations}

      The functions above run operations of the generated REST API,
      [Cloudflare_api_r2]. These functions give the operations, which the
      runner's [Client.download] and [Client.upload] take to stream an
      object, and what you need to run other operations of the bucket
      with the runner's [Client.run]. *)

  val client : t -> client
  (** The client that {!v} was given. *)

  val account_id : t -> string
  (** The account's identifier. *)

  val bucket : t -> string
  (** The bucket's name. *)

  val get_op : t -> string -> string Cloudflare_runtime.op
  (** [get_op bucket key] reads the object [key], whose content is the
      response body. A missing object is an [Api] error with status 404. *)

  val put_op : t -> string -> Cloudflare_api_r2.Objects.R2_put_object_result.t Cloudflare_runtime.op
  (** [put_op bucket key] stores the object [key], from the body that the
      runner's [upload] sends. Its own body is empty. *)

  val info_of_headers : string -> (string * string) list -> Cloudflare_r2.info
  (** [info_of_headers key headers] is what the headers of a response to
      {!get_op} say of the object [key]. *)

  val delete_op : t -> string -> Cloudflare_api_r2.Objects.R2_delete_object_result.t option Cloudflare_runtime.op
  (** [delete_op bucket key] deletes the object [key], as {!delete} does.
      A missing object is an [Api] error with status 404. *)
end
