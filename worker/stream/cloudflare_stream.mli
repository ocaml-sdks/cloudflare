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

val of_chunks : ?on_cancel:(unit -> unit) -> (unit -> string option Lwt.t) -> t
(** [of_chunks next] is a stream whose chunks are produced, on demand, by
    [next] ([None] ends the stream). [on_cancel] is called if the stream is
    cancelled (e.g. its reader gives up), to release what [next] uses. *)

val of_string : string -> t

val to_lwt_stream : t -> string Lwt_stream.t
(** The chunks of a JS stream, read on demand. *)

val to_cancellable_lwt_stream : t -> string Lwt_stream.t * (unit -> unit)
(** {!to_lwt_stream}, and a function cancelling the JS stream (to give up
    on it: its source is told to stop). *)

val of_lwt_stream : ?on_cancel:(unit -> unit) -> string Lwt_stream.t -> t
(** A JS stream pulling its chunks from an Lwt stream (e.g. a REST download
    from [Cloudflare_lwt.download], to send as a response). [on_cancel]:
    see {!of_chunks} (e.g. the download's [close]). *)

(** {1 Exceptions crossing into JavaScript}

    An OCaml exception that reaches JavaScript as is (a rejection reason, a
    stream error) is unreadable there: an array under js_of_ocaml, an opaque
    [WebAssembly.Exception] under wasm_of_ocaml. *)

val js_error_of_exn : exn -> Js_of_ocaml.Js.Unsafe.any
(** A JavaScript [Error] for an OCaml exception: name ["OCamlException"],
    message [Printexc.to_string e]; or, for [Js.Js_error.Exn err] (a JS
    error caught by OCaml code), [err] itself. *)

val promise_of_lwt : 'a Lwt.t -> Js_of_ocaml.Js.Unsafe.any
(** A JavaScript promise for an Lwt thread, rejected with
    {!js_error_of_exn} if the thread fails. *)
