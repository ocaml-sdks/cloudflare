(** Receiving email in a Worker.

    A Worker can receive the emails that Cloudflare's {b Email Routing}
    sends it, with an [email] handler, which {!handle} registers. This
    one rejects spam, and forwards the rest:
    {[
      let () =
        Cloudflare_email.handle (fun msg _env _ctx ->
            if Cloudflare_email.header msg "subject" = Some "spam" then (
              Cloudflare_worker_bindings.Incoming_email.set_reject msg "no, thanks";
              Lwt.return ())
            else Lwt.map ignore (Cloudflare_email.forward msg "me@example.com"))
    ]}

    Messages are [Cloudflare_worker_bindings.Incoming_email.t]s, a
    generated binding, which gives their sender and recipient ([from] and
    [to_]), the whole message as a stream ([raw]), and the actions:
    [set_reject], [forward], [reply] with a message built from fields, and
    [reply_message] with a [Cloudflare_email_message.t]. This module adds
    the headers, the message as a string, and [forward] with headers as an
    OCaml list. To send email, use a [send_email] binding,
    [Cloudflare_worker_bindings.Send_email]. *)

val handle :
  (Cloudflare_worker_bindings.Incoming_email.t ->
  Cloudflare_worker.env ->
  Cloudflare_worker.ctx ->
  unit Lwt.t) ->
  unit
(** [handle f] registers [f] as the Worker's [email] handler, which gets
    each message, the environment and the context. Call it during
    initialisation, before [Cloudflare_worker.run]; it raises
    [Invalid_argument] after. When an exception escapes [f], it is logged,
    and the delivery fails. *)

val header :
  Cloudflare_worker_bindings.Incoming_email.t -> string -> string option
(** [header msg name] is the value of the header [name], whose case does
    not matter, or [None] if there is none. Several headers of that name
    are joined with commas. *)

val headers :
  Cloudflare_worker_bindings.Incoming_email.t -> (string * string) list
(** All the headers, with their names in lowercase. *)

val raw_string : Cloudflare_worker_bindings.Incoming_email.t -> string Lwt.t
(** The whole message, headers and body, as RFC 5322 defines it, read into
    memory. [Cloudflare_worker_bindings.Incoming_email.raw] gives it as a
    stream. *)

val forward :
  ?headers:(string * string) list ->
  Cloudflare_worker_bindings.Incoming_email.t ->
  string ->
  Cloudflare_worker_bindings.Incoming_email.Send_result.t option Lwt.t
(** [forward msg address] forwards [msg] to [address], which must be a
    verified destination address of the account. [headers] are added to
    the message, and only [X-] headers are allowed. On Cloudflare, the
    result is [None], since Cloudflare gives no message id for a forward.
    [wrangler dev] gives one. *)
