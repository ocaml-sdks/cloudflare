(** JavaScript [ReadableStream]s of bytes, in a Worker (or a browser),
    with Lwt.

    A stream can be passed along without going through OCaml (e.g. from an
    R2 object to a response), read chunk by chunk ({!iter}), or produced by
    OCaml code ({!of_chunks}). *)

type t

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
val to_any : t -> Js_of_ocaml.Js.Unsafe.any

val iter : (string -> unit Lwt.t) -> t -> unit Lwt.t
(** [iter f s] reads [s] to the end, calling [f] on each chunk (bytes),
    one at a time. *)

val fold : ('acc -> string -> 'acc Lwt.t) -> 'acc -> t -> 'acc Lwt.t

val to_string : t -> string Lwt.t
(** The whole content, in memory. *)

val of_chunks : (unit -> string option Lwt.t) -> t
(** [of_chunks next] is a stream whose chunks are produced, on demand, by
    [next] ([None] ends the stream). *)

val of_string : string -> t
