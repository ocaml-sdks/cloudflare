(** Email messages to send from a Worker.

    A message to send is a sender, a recipient and a raw message, as RFC
    5322 defines it, headers included: the runtime's [EmailMessage] class,
    from [cloudflare:email]. [Cloudflare_worker_bindings.Send_email.send_message]
    sends one, and [Cloudflare_worker_bindings.Incoming_email.reply_message]
    sends one as a reply to a message received:
    {[
      let notify env text =
        let raw =
          String.concat "\r\n"
            [ "From: worker@example.com"; "To: me@example.com"; "Subject: Notification";
              "Message-ID: <notification@example.com>"; ""; text ]
        in
        let mail = Cloudflare_worker_bindings.Send_email.of_env env "MAIL" in
        Lwt.map ignore
          (Cloudflare_worker_bindings.Send_email.send_message mail
             (Cloudflare_email_message.make ~from:"worker@example.com" ~to_:"me@example.com" raw))
    ]} *)

type t
(** A message to send. *)

val make : from:string -> to_:string -> string -> t
(** [make ~from ~to_ raw] is the message [raw] from [from] to [to_]. [raw]
    is the whole message, with its headers, such as [From:], [To:],
    [Subject:] and [Message-ID:], and its body. Raises [Invalid_argument]
    in a program that [worker-bundle] did not bundle, since the bundle's
    entry point provides the class. *)

val from : t -> string
(** The sender's address. *)

val to_ : t -> string
(** The recipient's address. *)

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
(** The message, as the runtime's [EmailMessage] object. *)

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** [of_any v] is the [EmailMessage] object [v]. Nothing is checked. *)
