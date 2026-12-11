(** What every REST implementation of Queues gives:
    [Cloudflare_queues_lwt], [Cloudflare_queues_eio],
    [Cloudflare_queues_async] and
    [Cloudflare_worker_eio.Rest.Queues]: a producer, and a pull consumer. *)

module type S = sig
  include Cloudflare_queues.Producer_ext

  type client
  (** The runner's client, such as a [Cloudflare_lwt.Client.t], with the
      credentials and settings of the requests. *)

  val v : account_id:string -> queue_id:string -> client -> t
  (** [v ~account_id ~queue_id client] is the queue [queue_id] of the
      account [account_id], reached with [client]. *)

  (** {1 Pulling messages}

      A program outside Workers consumes a queue by pulling messages, then
      acknowledging them. The queue needs a consumer of type [http_pull],
      which Cloudflare's dashboard or [wrangler queues consumer http add]
      creates. *)

  type lease
  (** What identifies a pulled message to {!ack}, until the message is
      acknowledged or given back. *)

  val pull :
    ?batch_size:int ->
    ?visibility_timeout_ms:int ->
    t ->
    (Cloudflare_queues.message * lease) list Io.t
  (** [pull queue] leases at most [batch_size] messages, by default 5 and
      at most 100, each with its lease. For [visibility_timeout_ms]
      milliseconds, by default 30 s and at most 12 hours, no other
      consumer gets them. A message that is not acknowledged by then is
      delivered again.

      The kind of a message's body follows the content type in its
      metadata, [CF-Content-Type]: [json] gives a [`Json] body, when the
      body parses as JSON, [bytes] a [`Bytes] body, and others a [`Text]
      body. A [json] or [bytes] body that arrives in base64, as Cloudflare
      documents, is decoded. *)

  val ack : ?retry:(lease * int option) list -> t -> lease list -> unit Io.t
  (** [ack queue leases] acknowledges the messages of [leases], which are
      then removed from the queue. [retry] gives messages back to the
      queue, each after an optional delay in seconds.

      When Cloudflare answers with warnings, for example about leases that
      expired, the call fails with [Cloudflare_runtime.Error (Runtime msg)],
      where [msg] lists them. The other messages are acknowledged or given
      back all the same. *)

  (** {1 The generated operations}

      The functions above run operations of the generated REST API,
      [Cloudflare_api_queues]. These functions give the operations, which
      you can change before running them with the runner's [run],
      and what you need to run other operations of the queue. *)

  val client : t -> client
  (** The client that {!v} was given. *)

  val account_id : t -> string
  (** The account's identifier. *)

  val queue_id : t -> string
  (** The queue's identifier. *)

  val send_op :
    ?delay_seconds:int ->
    t ->
    Cloudflare_queues.payload ->
    Cloudflare_api_queues.Messages.Push_result.t Cloudflare_runtime.op
  (** [send_op queue payload] sends a message, as {!send} does. *)

  val send_batch_op :
    ?delay_seconds:int ->
    t ->
    Cloudflare_queues.payload list ->
    Cloudflare_api_queues.Messages.Push_result.t Cloudflare_runtime.op
  (** [send_batch_op queue payloads] sends messages, as {!send_batch}
      does. *)

  val pull_op :
    ?batch_size:int ->
    ?visibility_timeout_ms:int ->
    t ->
    Cloudflare_api_queues.Messages.Pull_result.t Cloudflare_runtime.op
  (** [pull_op queue] pulls messages, as {!pull} does, and returns them as
      Cloudflare sends them. *)

  val ack_op :
    ?retry:(lease * int option) list ->
    t ->
    lease list ->
    Cloudflare_api_queues.Messages.Ack_result.t Cloudflare_runtime.op
  (** [ack_op queue leases] acknowledges messages, as {!ack} does, and
      returns Cloudflare's answer, warnings included. *)
end
