(** What every REST implementation of KV gives: [Cloudflare_services_lwt.Kv],
    [Cloudflare_services_eio.Kv], [Cloudflare_services_async.Kv] and
    [Cloudflare_worker_eio.Rest.Kv]. *)

module type S = sig
  include Cloudflare_kv.Ext

  type client
  (** The runner's client, such as a [Cloudflare_lwt.Client.t], with the
      credentials and settings of the requests. *)

  val v : account_id:string -> namespace_id:string -> client -> t
  (** [v ~account_id ~namespace_id client] is the namespace
      [namespace_id] of the account [account_id], reached with [client].
      A namespace that does not exist makes every call fail, rather than
      look empty. *)

  (** {1 The generated operations}

      The functions above run operations of the generated REST API,
      [Cloudflare_api_kv]. These functions give the operations, which you
      can change before running them with the runner's [Client.run], and
      what you need to run other operations of the namespace. *)

  val client : t -> client
  (** The client that {!v} was given. *)

  val account_id : t -> string
  (** The account's identifier. *)

  val namespace_id : t -> string
  (** The namespace's identifier. *)

  val get_op : t -> string -> string Cloudflare_runtime.op
  (** [get_op kv key] reads the value of [key], as {!get} does. A missing
      key is an [Api] error with status 404. *)

  val metadata_op : t -> string -> Cloudflare_api_kv.Metadata.List_metadata.t Cloudflare_runtime.op
  (** [metadata_op kv key] reads the metadata of [key], as
      {!get_with_metadata} does after reading the value. *)

  val put_op :
    ?expiration:float ->
    ?expiration_ttl:int ->
    ?metadata:Jsont.json ->
    t ->
    string ->
    string ->
    Jsont.json option Cloudflare_runtime.op
  (** [put_op kv key value] stores [value], as {!put} does. The value is
      the request body, or with [metadata], a part of a
      [multipart/form-data] body. *)

  val delete_op : t -> string -> unit Cloudflare_runtime.op
  (** [delete_op kv key] deletes [key], as {!delete} does. *)

  val list_op :
    ?prefix:string ->
    ?limit:int ->
    ?cursor:string ->
    t ->
    Cloudflare_api_kv.Keys.Key.t Cloudflare_runtime.page Cloudflare_runtime.op
  (** [list_op kv] lists keys, as {!list} does, without checking
      [limit]. *)
end
