(** The signature of the R2 instances ([Cloudflare_services_lwt.R2],
    [Cloudflare_services_eio.R2], ...). *)

module type S = sig
  include Cloudflare_r2.S

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...). *)

  val v : account_id:string -> bucket:string -> client -> t

  (** {1 The generated layer}

      The operations the functions above run (and the runners' streaming
      functions), and what is needed to run others ([Cloudflare_api_r2]),
      with the runner's [Client.run]. *)

  val client : t -> client
  val account_id : t -> string
  val bucket : t -> string

  val get_op : t -> string -> string Cloudflare_runtime.op
  (** Reads an object (its body is raw bytes). *)

  val put_op : t -> string -> Cloudflare_api_r2.Objects.R2_put_object_result.t Cloudflare_runtime.op
  (** Writes an object, from the body given to the runner's [upload]. *)

  val info_of_headers : string -> (string * string) list -> Cloudflare_r2.info
  (** [info_of_headers key headers]: from the headers of a {!get_op}
      response. *)

  val delete_op : t -> string -> Cloudflare_api_r2.Objects.R2_delete_object_result.t option Cloudflare_runtime.op
  (** {!delete}'s (a missing object is a 404). *)
end
