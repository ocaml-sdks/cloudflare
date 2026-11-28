(** The signature of the KV instances ([Cloudflare_services_lwt.Kv], [Cloudflare_services_eio.Kv], ...). *)

module type S = sig
  include Cloudflare_kv.S

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...). *)

  val v : account_id:string -> namespace_id:string -> client -> t

  (** {1 The generated layer}

      The operations the functions above run, and what is needed to run
      others ([Cloudflare_api_kv]), with the runner's [Client.run]. *)

  val client : t -> client
  val account_id : t -> string
  val namespace_id : t -> string

  val get_op : t -> string -> string Cloudflare_runtime.op
  (** {!get}'s (a missing key is a 404). *)

  val metadata_op : t -> string -> Cloudflare_api_kv.Metadata.List_metadata.t Cloudflare_runtime.op
  (** The key's metadata, as {!get_with_metadata} reads it. *)

  val put_op :
    ?expiration:float ->
    ?expiration_ttl:int ->
    ?metadata:Jsont.json ->
    t ->
    string ->
    string ->
    Jsont.json option Cloudflare_runtime.op
  (** {!put}'s: the value as the raw body, or, with [metadata], as
      [multipart/form-data]. *)

  val delete_op : t -> string -> Jsont.json option Cloudflare_runtime.op

  val list_op :
    ?prefix:string ->
    ?limit:int ->
    ?cursor:string ->
    t ->
    Cloudflare_api_kv.Keys.Key.t Cloudflare_runtime.page Cloudflare_runtime.op
end
