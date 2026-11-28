(** Workers RPC: typed methods, for Durable Objects
    ([Cloudflare_durable_object]) and service bindings
    ([Cloudflare_worker.Service], and [Cloudflare_worker.run ~methods]).

    A method is described once ({!Method.v}) and shared by its callers
    ({!call}) and its implementation ({!implement}). Arguments and results
    travel as JS values (their JSON encoding), so JavaScript code can call
    OCaml methods, and the other way round, as [stub.name(arg)]. *)

type any = Js_of_ocaml.Js.Unsafe.any

module Method : sig
  type ('a, 'b) t

  val v : string -> 'a Jsont.t -> 'b Jsont.t -> ('a, 'b) t
  (** [v name arg result]: a method taking one argument. Raises
      [Invalid_argument] for a name the runtime reserves ([fetch], [alarm],
      [queue], …). *)

  val name : ('a, 'b) t -> string
end

(** {1 Calling} *)

val call : any -> ('a, 'b) Method.t -> 'a -> 'b Lwt.t
(** [call stub m arg]. A failure of the method (e.g. an OCaml exception
    raised by its implementation, with its message) is
    [Cloudflare_lwt.Error (Runtime _)]. *)

val call_js : any -> string -> any array -> any Lwt.t
(** Any method, with JS arguments and result. *)

(** {1 Implementing} *)

type 'ctx handler
(** The implementation of a method, given a context ['ctx] (e.g. the
    Worker's environment). *)

val implement : ('a, 'b) Method.t -> ('ctx -> 'a -> 'b Lwt.t) -> 'ctx handler
val implement_js : string -> ('ctx -> any array -> any Lwt.t) -> 'ctx handler

val name : _ handler -> string

val dispatch : 'ctx handler -> 'ctx -> any array -> any
(** [dispatch h ctx args]: run the method for a JS call, returning a
    promise (rejected with a readable JS error if the method fails). For
    libraries that export methods to JavaScript. *)
