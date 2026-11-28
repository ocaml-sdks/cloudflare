(** Helpers for bindings to Workers runtime APIs: calling JS methods,
    turning JS failures into [Cloudflare_lwt.Error], and converting values.

    JS values that stand for JSON go through [JSON.parse] /
    [JSON.stringify], not [Js_of_ocaml.Json], which (de)serialises OCaml
    values. *)

open Js_of_ocaml

type any = Js.Unsafe.any

val absent : any -> bool
(** [null] or [undefined]. *)

val opt : (any -> 'a) -> any -> 'a option
(** [None] if {!absent}. *)

val obj : (string * any option) list -> any
(** A JS object with the members that are [Some _]. *)

val str : any -> string
val js_str : string -> any
val float : any -> float
(** A JS number (also under wasm_of_ocaml, where numbers are boxed). *)

val bool : any -> bool
val list : any -> any list
(** The elements of a JS array. *)

val array : any list -> any

val bytes : string -> any
(** A [Uint8Array] holding the bytes. *)

val bytes_of_buffer : any -> string
(** The bytes of an [ArrayBuffer]. *)

(** {1 Failures} *)

val error : string -> exn
(** [Cloudflare_lwt.Error (Runtime msg)]. *)

val message : what:string -> any -> string
(** The message of a JS error ([what ^ " failed"] if it has none). *)

val await : what:string -> any -> any Lwt.t
(** Wait for a JS promise. A rejection becomes [Cloudflare_lwt.Error
    (Runtime message)]; [what] names the operation in messages without
    one. *)

val meth_call : any -> string -> any array -> any
(** [meth_call o m args] is [o[m](...args)]. Unlike
    [Js.Unsafe.meth_call], it does not go through [Function.prototype.apply],
    which RPC stubs (service bindings, Durable Objects) would take for a
    remote method. *)

val args : any option list -> any array
(** Positional arguments: [None] is [undefined]; trailing [None]s are
    dropped. *)

val call : what:string -> any -> string -> any array -> any Lwt.t
(** [call ~what o m args]: {!await} [o[m](...args)] (with {!meth_call}). *)

val sync : what:string -> (unit -> 'a) -> 'a
(** Run a synchronous JS call: a JS exception becomes
    [Cloudflare_lwt.Error (Runtime message)]. *)

(** {1 JSON values} *)

val bytes_jsont : string Jsont.t
(** Bytes, as JSON arrays of numbers: {!decode} turns [ArrayBuffer]s and
    typed arrays into such arrays. ({!encode} gives a JS array, not an
    [ArrayBuffer].) *)

val of_json : Jsont.json -> any
val to_json : any -> Jsont.json

val encode : 'a Jsont.t -> 'a -> any
(** The JS value of an OCaml value, through its JSON encoding. Raises
    [Invalid_argument] if it cannot be encoded. *)

val decode : what:string -> 'a Jsont.t -> any -> 'a
(** The OCaml value of a JS value, through JSON (typed arrays as arrays).
    Raises
    [Cloudflare_lwt.Error (Runtime _)] if it cannot be decoded. *)
