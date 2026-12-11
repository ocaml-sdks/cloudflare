(** The JavaScript streams and TCP sockets of {!Cloudflare_worker_eio} as
    Eio flows, and back, for code written over Eio's flows.

    {b Under wasm_of_ocaml.} Eio's flows carry their bytes in [Cstruct.t]
    buffers, and cstruct implements some of its functions with C
    primitives that only js_of_ocaml provides, in JavaScript. Under
    wasm_of_ocaml, those primitives are missing. Under js_of_ocaml, all
    of this library works as usual.
    - Build Workers that use this library in release mode, which links
      the whole program into one WebAssembly module. In dune's dev
      profile, which compiles each module to a WebAssembly module of its
      own, a Worker that links cstruct does not start at all.
    - In release mode, [Cstruct.create], the [Cstruct.blit] functions,
      [Cstruct.to_string], and the Eio functions that use them, such as
      [Eio.Buf_read], fail with "not implemented" when they are called.
      This library does not call them, and its {!new_buffer} and
      {!buffer_to_string} replace [Cstruct.create] and [Cstruct.to_string]
      in your own code.

    The [wasm] branch of
    {{:https://github.com/ocaml-wasm/ocaml-cstruct}ocaml-wasm/ocaml-cstruct}
    adds the missing primitives. *)

val of_stream :
  Cloudflare_worker_eio.Stream.t -> Eio.Flow.source_ty Eio.Resource.t
(** [of_stream s] is a flow that reads the stream [s], which it locks. *)

val to_stream : _ Eio.Flow.source -> Cloudflare_worker_eio.Stream.t
(** [to_stream flow] is a stream that reads [flow] as the stream is read,
    up to 64 KiB at a time, to send as a response body for instance. *)

val of_socket :
  Cloudflare_worker_eio.Socket.t -> Eio.Flow.two_way_ty Eio.Resource.t
(** [of_socket s] is a flow that reads from and writes to the connection
    [s]. Do not also read [s] with [Cloudflare_worker_eio.Socket.read],
    since the two would share the incoming bytes.

    [Eio.Flow.shutdown flow `Send] closes this side of the connection,
    with [Cloudflare_worker_eio.Socket.close_write], and [`All] closes
    both sides, with [Cloudflare_worker_eio.Socket.close]. [`Receive]
    does nothing, since Cloudflare's sockets cannot close their reading
    side alone. *)

val new_buffer : int -> Cstruct.t
(** [new_buffer n] is a buffer of [n] bytes, like [Cstruct.create n], but
    without cstruct's C primitives. Its bytes are not initialised. *)

val buffer_to_string : Cstruct.t -> int -> string
(** [buffer_to_string buf n] is the first [n] bytes of [buf], like
    [Cstruct.to_string ~len:n buf], but without cstruct's C primitives. *)
