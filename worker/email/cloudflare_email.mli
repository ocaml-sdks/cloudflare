(** Receiving email: the [email] handler of a Worker that Email Routing
    sends messages to.

    {[
      let () =
        Cloudflare_email.handle (fun msg _env _ctx ->
            if Cloudflare_email.header msg "subject" = Some "spam" then (
              Cloudflare_worker_bindings.Incoming_email.set_reject msg "no, thanks";
              Lwt.return_unit)
            else Lwt.map ignore (Cloudflare_email.forward msg "me@example.com"))
    ]}

    Messages are [Cloudflare_worker_bindings.Incoming_email.t]s (generated): [from], [to_], [raw],
    [set_reject], [forward], [reply] (with a builder) and [reply_message]
    (with an [Cloudflare_email_message.t]). Sending messages from a Worker is
    [Cloudflare_worker_bindings.Send_email]. *)

val handle : (Cloudflare_worker_bindings.Incoming_email.t -> Cloudflare_worker.env -> Cloudflare_worker.ctx -> unit Lwt.t) -> unit
(** Register the handler: call during initialisation, before
    [Cloudflare_worker.run]. An exception escaping the handler is logged,
    and the delivery fails. *)

val header : Cloudflare_worker_bindings.Incoming_email.t -> string -> string option
(** A header of the message (case-insensitive name). *)

val headers : Cloudflare_worker_bindings.Incoming_email.t -> (string * string) list
(** All the headers (lowercase names). *)

val raw_string : Cloudflare_worker_bindings.Incoming_email.t -> string Lwt.t
(** The whole message (RFC 5322), in memory; [Cloudflare_worker_bindings.Incoming_email.raw] streams
    it. *)

val forward :
  ?headers:(string * string) list ->
  Cloudflare_worker_bindings.Incoming_email.t ->
  string ->
  Cloudflare_worker_bindings.Incoming_email.Send_result.t option Lwt.t
(** [forward msg rcpt], adding [headers] (only [X-] headers are allowed).
    The result is [None] on Cloudflare's edge, which gives no message ID
    for a forward (checked on 2026-11-29), contrary to the runtime's type
    declarations; local workerd gives one. *)
