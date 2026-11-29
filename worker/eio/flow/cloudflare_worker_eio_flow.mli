(** JavaScript streams and TCP sockets of {!Cloudflare_worker_eio} as Eio
    flows.

    Eio's flows carry their bytes in [Cstruct.t] buffers. Under
    wasm_of_ocaml, cstruct's C primitives are missing (cstruct implements
    them only in JavaScript, for js_of_ocaml), so:
    - [Cstruct.create], the [Cstruct.blit*] functions and
      [Cstruct.to_string], and the Eio functions using them (e.g.
      [Eio.Buf_read], [Eio.Flow.copy_string]), fail at run time with "not
      implemented"; this module avoids them, and {!new_buffer} and
      {!buffer_to_string} replace [Cstruct.create] and [Cstruct.to_string];
    - with separately compiled wasm modules (dune's dev profile), a Worker
      linking cstruct does not start at all ("Top-level await in module is
      unsettled"): build such Workers in release mode, or use cstruct's
      wasm runtime (branch [wasm] of
      {{:https://github.com/ocaml-wasm/ocaml-cstruct}ocaml-wasm/ocaml-cstruct}). *)

val of_stream : Cloudflare_worker_eio.Stream.t -> Eio.Flow.source_ty Eio.Resource.t
(** A stream as an Eio flow. *)

val to_stream : _ Eio.Flow.source -> Cloudflare_worker_eio.Stream.t
(** An Eio flow as a stream (read 64 KiB at a time, as it is consumed). *)

val of_socket : Cloudflare_worker_eio.Socket.t -> Eio.Flow.two_way_ty Eio.Resource.t
(** A socket as an Eio flow: [shutdown `Send] is
    [Cloudflare_worker_eio.Socket.close_write], [shutdown `All] is
    [Socket.close], and [shutdown `Receive] is a no-op (Cloudflare TCP
    sockets do not support half-closing the read side). Don't mix it with
    [Socket.read]. *)

val new_buffer : int -> Cstruct.t
val buffer_to_string : Cstruct.t -> int -> string
(** [Cstruct.create] and [Cstruct.to_string ~len], without cstruct's C
    primitives. *)
