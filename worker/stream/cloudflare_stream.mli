(** Streams of bytes, in a Worker or a browser, with Lwt.

    A {b stream} is a JavaScript [ReadableStream] of bytes, such as the
    body of a request or of an R2 object. A stream can go from a source to
    a response without its bytes entering OCaml's memory:
    {[
      let proxy _req _env _ctx =
        let open Lwt.Syntax in
        let+ upstream = Cloudflare_worker.fetch (Cloudflare_worker.Request.make "https://example.com/big") in
        match Cloudflare_worker.Response.body_stream upstream with
        | Some body -> Cloudflare_worker.Response.stream body
        | None -> Cloudflare_worker.Response.text ~status:502 "no body"
    ]}

    This module also reads streams chunk by chunk, with {!iter} or
    {!fold}, and makes them from OCaml, with {!of_chunks} or
    {!of_lwt_stream}. A stream can be read only once. When reading fails,
    the promise fails with [Cloudflare_lwt.Error (Runtime msg)]. *)

type t
(** A stream of bytes. *)

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** [of_any v] is the JavaScript [ReadableStream] [v]. Nothing is
    checked. *)

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
(** The stream, as a JavaScript [ReadableStream]. *)

(** {1 Reading} *)

val iter : (string -> unit Lwt.t) -> t -> unit Lwt.t
(** [iter f s] reads [s] to the end, and calls [f] on each chunk of bytes,
    one chunk at a time. *)

val fold : ('acc -> string -> 'acc Lwt.t) -> 'acc -> t -> 'acc Lwt.t
(** [fold f acc s] reads [s] to the end, and folds [f] over its chunks, in
    order. *)

val to_string : t -> string Lwt.t
(** Reads the whole stream into memory. *)

(** {1 Making streams} *)

val of_chunks : ?on_cancel:(unit -> unit) -> (unit -> string option Lwt.t) -> t
(** [of_chunks next] is a stream whose chunks [next] produces, one call at
    a time, when the reader asks for them; [None] ends the stream. If
    [next] fails, the stream fails, with the exception in its message.
    [on_cancel] is called when the reader gives up on the stream, to
    release what [next] uses. *)

val of_string : string -> t
(** [of_string s] is a stream of the bytes [s], in one chunk. *)

(** {1 Lwt streams} *)

val to_lwt_stream : t -> string Lwt_stream.t
(** The chunks of the stream, as an Lwt stream, read as it is consumed. *)

val to_cancellable_lwt_stream : t -> string Lwt_stream.t * (unit -> unit)
(** As {!to_lwt_stream}, with a function that gives up on the stream: its
    source is told to stop, and reading ends. *)

val of_lwt_stream : ?on_cancel:(unit -> unit) -> string Lwt_stream.t -> t
(** [of_lwt_stream s] is a stream whose chunks are read from [s] when the
    reader asks for them, such as the body of a REST download from
    [Cloudflare_lwt.download], to pass on as a response. [on_cancel] is
    as for {!of_chunks}: the download's [close], for instance. *)

(** {1 OCaml exceptions in JavaScript}

    An OCaml exception that reaches JavaScript as it is, as the reason of a
    rejected promise or the error of a stream, is unreadable there: an
    array under js_of_ocaml, an opaque [WebAssembly.Exception] under
    wasm_of_ocaml. These functions turn it into a JavaScript [Error], for
    code that hands promises to JavaScript. The handlers that the
    libraries of [cloudflare-worker] register already do this. *)

val js_error_of_exn : exn -> Js_of_ocaml.Js.Unsafe.any
(** [js_error_of_exn e] is a JavaScript [Error] named ["OCamlException"],
    whose message is [Printexc.to_string e]. When [e] is
    [Js_of_ocaml.Js_error.Exn err], a JavaScript error that OCaml code
    caught, it is [err] itself. *)

val promise_of_lwt : 'a Lwt.t -> Js_of_ocaml.Js.Unsafe.any
(** [promise_of_lwt p] is a JavaScript promise that resolves as [p] does.
    If [p] fails, the promise is rejected with {!js_error_of_exn} of the
    exception. *)
