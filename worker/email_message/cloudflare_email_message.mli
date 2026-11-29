(** An email to send, as the runtime's [EmailMessage] class (from
    [cloudflare:email]): a sender, a recipient and a raw RFC 5322 message.
    For [Cloudflare_worker_bindings.Send_email.send_message] and [Cloudflare_worker_bindings.Incoming_email.reply]. *)

type t

val make : from:string -> to_:string -> string -> t
(** [make ~from ~to_ raw]. [raw] is the whole message, headers included
    (e.g. [From:], [To:], [Subject:], [Message-ID:]). *)

val from : t -> string
val to_ : t -> string
val to_any : t -> Js_of_ocaml.Js.Unsafe.any
val of_any : Js_of_ocaml.Js.Unsafe.any -> t
