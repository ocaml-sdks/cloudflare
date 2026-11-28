(** R2 over the REST API (API token with "Workers R2 Storage"
    permissions), for any runner. *)

module Make (R : Cloudflare_runtime.RUNNER) : sig
  include Cloudflare_r2.S with module Io = R.Io

  val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> R.client -> t

  (** {1 For streaming}

      What the runners' streaming functions ([R2_rest.get_stream], ...)
      need. *)

  val base_url : t -> string option
  val auth : t -> Cloudflare_runtime.auth
  val client : t -> R.client

  val get_op : t -> string -> string Cloudflare_runtime.op
  (** Reads an object (its body is raw bytes). *)

  val put_op : t -> string -> Cloudflare_api_r2.Objects.R2_put_object_result.t Cloudflare_runtime.op
  (** Writes an object, from the body given to the runner's [upload]. *)

  val info_of_headers : string -> (string * string) list -> Cloudflare_r2.info
  (** [info_of_headers key headers]: from the headers of a {!get_op}
      response. *)
end
