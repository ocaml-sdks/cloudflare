(** The signature of the D1 instances ([Cloudflare_services_lwt.D1],
    [Cloudflare_services_eio.D1], ...). *)

module type S = sig
  include Cloudflare_d1.S

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...). *)

  val v : account_id:string -> database_id:string -> client -> t

  (** {1 The generated layer}

      The operations the functions above run, and what is needed to run
      others ([Cloudflare_api_d1]), with the runner's [Client.run]. *)

  val client : t -> client
  val account_id : t -> string
  val database_id : t -> string

  val query_op :
    ?params:Cloudflare_d1.param list ->
    t ->
    'a Jsont.t ->
    string ->
    ('a list * Cloudflare_d1.meta) list Cloudflare_runtime.op
  (** One statement ([POST /query]), its rows decoded with the codec: what
      {!all}, {!first} and {!run} run. *)

  val batch_op :
    t -> (string * Cloudflare_d1.param list) list -> (unit list * Cloudflare_d1.meta) list Cloudflare_runtime.op
  (** {!batch}'s. *)
end
