(** Queues over the Cloudflare REST API (API token with "Queues: Edit").
    Works wherever [Cloudflare_lwt] does. For Eio and Async:
    [Cloudflare_services_eio.Queues], [Cloudflare_services_async.Queues]. *)

include Cloudflare_queues.Producer with module Io = Cloudflare_lwt.Io

val v : account_id:string -> queue_id:string -> Cloudflare_lwt.Client.t -> t
(** E.g. [v ~account_id ... (Cloudflare_lwt.Client.from_env ())]. *)

(** {1 HTTP pull consumers}

    The queue must have a consumer of type [http_pull]. *)

type lease
(** Identifies a pulled message until it is acknowledged or retried. *)

val pull : ?batch_size:int -> ?visibility_timeout_ms:int -> t -> (Cloudflare_queues.message * lease) list Lwt.t
(** Lease up to [batch_size] messages (default 5, at most 100) for
    [visibility_timeout_ms] (default 30 s): they are delivered again if not
    acknowledged in time. *)

val ack : ?retry:(lease * int option) list -> t -> lease list -> unit Lwt.t
(** [ack q leases] acknowledges messages; [retry] gives messages back to the
    queue, after an optional delay in seconds. *)
