(** What every REST implementation of D1 gives: [Cloudflare_services_lwt.D1],
    [Cloudflare_services_eio.D1], [Cloudflare_services_async.D1] and
    [Cloudflare_worker_eio.Rest.D1]. *)

module type S = sig
  include Cloudflare_d1.S

  type client
  (** The runner's client, such as a [Cloudflare_lwt.Client.t], with the
      credentials and settings of the requests. *)

  val v : account_id:string -> database_id:string -> client -> t
  (** [v ~account_id ~database_id client] is the database [database_id]
      of the account [account_id], reached with [client]. *)

  (** {1 The generated operations}

      The functions above run operations of the generated REST API,
      [Cloudflare_api_d1]. These functions give the operations, which you
      can change before running them with the runner's [Client.run], and
      what you need to run other operations of the database. *)

  val client : t -> client
  (** The client that {!v} was given. *)

  val account_id : t -> string
  (** The account's identifier. *)

  val database_id : t -> string
  (** The database's identifier. *)

  val query_op :
    ?params:Cloudflare_d1.param list ->
    t ->
    'a Jsont.t ->
    string ->
    ('a list * Cloudflare_d1.meta) list Cloudflare_runtime.op
  (** [query_op db row sql] runs the statement [sql] with the [/query]
      operation, as {!all} and {!run} do, and decodes the rows of its
      result with [row]. The response holds one result for each
      statement. {!first} sends the same request, but decodes only the
      first row. *)

  val batch_op :
    t -> (string * Cloudflare_d1.param list) list -> (unit list * Cloudflare_d1.meta) list Cloudflare_runtime.op
  (** [batch_op db statements] runs the statements in one transaction, as
      {!batch} does, and ignores their rows. *)
end
