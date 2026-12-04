(** Helpers for writing bindings to the APIs of the Workers runtime.

    The libraries of [cloudflare-worker] use these functions to call
    JavaScript methods, to turn JavaScript failures into
    [Cloudflare_lwt.Error (Runtime msg)], and to convert values between
    OCaml and JavaScript. They are for writing bindings to APIs that these
    libraries do not cover. A Worker that only uses the bindings has no
    need for them. *)

open Js_of_ocaml

type any = Js.Unsafe.any
(** A JavaScript value. *)

val absent : any -> bool
(** Whether a value is [null] or [undefined]. *)

val opt : (any -> 'a) -> any -> 'a option
(** [opt f v] is [None] if [v] is {!absent}, [Some (f v)] otherwise. *)

val obj : (string * any option) list -> any
(** A JavaScript object with the members whose values are [Some _], such as
    an object of options. *)

val str : any -> string
(** The OCaml string of a JavaScript string. *)

val js_str : string -> any
(** The JavaScript string of an OCaml string. *)

val float : any -> float
(** The float of a JavaScript number, which works under wasm_of_ocaml too,
    where numbers are boxed. *)

val bool : any -> bool
(** The OCaml boolean of a JavaScript boolean. *)

val list : any -> any list
(** The elements of a JavaScript array. *)

val array : any list -> any
(** A JavaScript array of these values. *)

val bytes : string -> any
(** A [Uint8Array] holding the bytes of a string. *)

val bytes_of_buffer : any -> string
(** The bytes of an [ArrayBuffer]. *)

(** {1 Failures} *)

val error : string -> exn
(** [error msg] is [Cloudflare_lwt.Error (Runtime msg)]. *)

val message : what:string -> any -> string
(** [message ~what e] is the message of the JavaScript error [e], or
    [what ^ " failed"] if it has none. *)

val await : what:string -> any -> any Lwt.t
(** [await ~what p] waits for the JavaScript promise [p]. If [p] is
    rejected, the Lwt promise fails with
    [Cloudflare_lwt.Error (Runtime msg)], where [msg] is the error's
    message, or [what ^ " failed"] if it has none: [what] names the
    operation. *)

val meth_call : any -> string -> any array -> any
(** [meth_call o m args] calls the method [m] of [o] with [args], as
    [o[m](...args)] does in JavaScript. Use it for the RPC stubs of service
    bindings and Durable Objects, where [Js.Unsafe.meth_call] would call a
    remote method named [apply]. *)

val args : any option list -> any array
(** Positional arguments, with [undefined] for [None]. The [None]s at the
    end are dropped, so that the JavaScript function sees fewer
    arguments. *)

val call : what:string -> any -> string -> any array -> any Lwt.t
(** [call ~what o m args] calls the method [m] of [o] with {!meth_call},
    and waits for the promise it returns with {!await}. A JavaScript
    exception raised by the call fails the Lwt promise in the same way. *)

val sync : what:string -> (unit -> 'a) -> 'a
(** [sync ~what f] runs [f ()], which makes synchronous JavaScript calls,
    and turns a JavaScript exception into
    [Cloudflare_lwt.Error (Runtime msg)]. *)

(** {1 JSON values}

    These functions convert between OCaml values and JavaScript values
    through JSON: the OCaml value is encoded with its jsont codec, and the
    JSON text goes through JavaScript's [JSON.parse] and
    [JSON.stringify]. *)

val bytes_jsont : string Jsont.t
(** A codec for bytes. {!decode} accepts an [ArrayBuffer], a typed array or
    a [DataView], and {!encode} gives a [Uint8Array]. *)

val of_json : Jsont.json -> any
(** The JavaScript value of a JSON value. *)

val to_json : any -> Jsont.json
(** The JSON value of a JavaScript value. *)

val encode : 'a Jsont.t -> 'a -> any
(** [encode codec v] is the JavaScript value of [v], through its JSON
    encoding with [codec]. Raises [Invalid_argument] if [v] cannot be
    encoded. *)

val decode : what:string -> 'a Jsont.t -> any -> 'a
(** [decode ~what codec v] is the OCaml value of the JavaScript value [v],
    decoded from JSON with [codec], where typed arrays are arrays of
    numbers. Raises [Cloudflare_lwt.Error (Runtime msg)] if it does not
    decode, with [what] at the start of [msg]. *)
