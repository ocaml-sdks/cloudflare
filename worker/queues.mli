(** Queues through a queue producer binding, inside a Worker. *)

include Cloudflare_queues.Producer_ext with module Io = Cloudflare_lwt.Io

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

val send_bytes : ?delay_seconds:int -> t -> string -> unit Lwt.t
(** A raw-bytes message (content type ["bytes"]). *)

(**/**)

val body_of_js : Js_of_ocaml.Js.Unsafe.any -> Cloudflare_queues.body
(** The body of a received message (used by [Cloudflare_worker]). *)
