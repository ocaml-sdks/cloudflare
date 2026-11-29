(** The signature of the Queues instances ([Cloudflare_services_lwt.Queues],
    [Cloudflare_services_eio.Queues], ...). *)

module type S = sig
  include Cloudflare_queues.Producer_ext

  type client
  (** The runner's client ([Cloudflare_lwt.Client.t], ...). *)

  val v : account_id:string -> queue_id:string -> client -> t

  (** {1 HTTP pull consumers}

      The queue must have a consumer of type [http_pull]. *)

  type lease
  (** Identifies a pulled message until it is acknowledged or retried. *)

  val pull : ?batch_size:int -> ?visibility_timeout_ms:int -> t -> (Cloudflare_queues.message * lease) list Io.t
  (** Lease up to [batch_size] messages (default 5, at most 100) for
      [visibility_timeout_ms] (default 30 s): they are delivered again if
      not acknowledged in time. *)

  val ack : ?retry:(lease * int option) list -> t -> lease list -> unit Io.t
  (** [ack q leases] acknowledges messages; [retry] gives messages back to
      the queue, after an optional delay in seconds. If the API returns
      warnings (e.g. leases that expired), it fails with
      [Cloudflare_runtime.Error (Runtime _)] listing them, the other
      acknowledgements having been applied. *)

  (** {1 The generated layer}

      The operations the functions above run, and what is needed to run
      others ([Cloudflare_api_queues]), with the runner's [Client.run]. *)

  val client : t -> client
  val account_id : t -> string
  val queue_id : t -> string
  val send_op : ?delay_seconds:int -> t -> Cloudflare_queues.payload -> Cloudflare_api_queues.Messages.Push_result.t Cloudflare_runtime.op

  val send_batch_op :
    ?delay_seconds:int -> t -> Cloudflare_queues.payload list -> Cloudflare_api_queues.Messages.Push_result.t Cloudflare_runtime.op

  val pull_op :
    ?batch_size:int -> ?visibility_timeout_ms:int -> t -> Cloudflare_api_queues.Messages.Pull_result.t Cloudflare_runtime.op

  val ack_op :
    ?retry:(lease * int option) list -> t -> lease list -> Cloudflare_api_queues.Messages.Ack_result.t Cloudflare_runtime.op
end
