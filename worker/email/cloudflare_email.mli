(** Receiving email: the [email] handler of a Worker that Email Routing
    sends messages to.

    {[
      let () =
        Cloudflare_email.handle (fun msg _env _ctx ->
            if Cloudflare_email.header msg "subject" = Some "spam" then (
              Incoming_email.set_reject msg "no, thanks";
              Lwt.return_unit)
            else Lwt.map ignore (Cloudflare_email.forward msg "me@example.com"))
    ]}

    Messages are [Incoming_email.t]s (generated): [from], [to_], [raw],
    [set_reject], [forward], [reply] (with a builder) and [reply_message]
    (with an [Email_message.t]). Sending messages from a Worker is
    [Send_email_binding]. *)

val handle : (Incoming_email.t -> Cloudflare_worker.env -> Cloudflare_worker.ctx -> unit Lwt.t) -> unit
(** Register the handler: call during initialisation, before
    [Cloudflare_worker.run]. An exception escaping the handler is logged,
    and the delivery fails. *)

val header : Incoming_email.t -> string -> string option
(** A header of the message (case-insensitive name). *)

val headers : Incoming_email.t -> (string * string) list
(** All the headers (lowercase names). *)

val raw_string : Incoming_email.t -> string Lwt.t
(** The whole message (RFC 5322), in memory; [Incoming_email.raw] streams
    it. *)

val forward : ?headers:(string * string) list -> Incoming_email.t -> string -> Incoming_email.Send_result.t Lwt.t
(** [forward msg rcpt], adding [headers] (only [X-] headers are allowed). *)
