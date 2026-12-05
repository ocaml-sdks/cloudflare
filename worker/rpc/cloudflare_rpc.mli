(** Typed RPC methods, for calls between Workers and to Durable Objects.

    An {b RPC method} is a function of a Worker or a Durable Object that
    other Workers can call. You describe a method once, with {!Method.v},
    by its name and the jsont codecs of its argument and result. The same
    value then serves the callers, with {!call}, and the implementation,
    with {!implement}, so both sides agree on the types:
    {[
      let greet = Cloudflare_rpc.Method.v "greet" Jsont.string Jsont.string

      let () =
        Cloudflare_worker.run
          ~methods:[ Cloudflare_rpc.implement greet (fun (_env, _ctx) name -> Lwt.return ("Hello, " ^ name)) ]
          ()
    ]}

    Arguments and results travel as the JavaScript values of their JSON
    encoding. A JavaScript Worker can therefore call an OCaml method as
    [stub.greet("Ada")], and OCaml can call JavaScript methods.

    Workers usually reach these functions through
    [Cloudflare_worker.Service] and [Cloudflare_worker.run ~methods] for
    calls between Workers, and through [Cloudflare_durable_object] for
    Durable Objects.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/durable_objects.html}RPC,
    Durable Objects, Workflows and Containers} has examples. *)

type any = Js_of_ocaml.Js.Unsafe.any
(** A JavaScript value. *)

(** Method descriptions. *)
module Method : sig
  type ('a, 'b) t
  (** A method taking an ['a] and returning a ['b]. *)

  val v : string -> 'a Jsont.t -> 'b Jsont.t -> ('a, 'b) t
  (** [v name arg result] is the method [name], whose argument is encoded
      with [arg] and its result with [result]. Raises [Invalid_argument]
      for the empty name, and for a name that the runtime or JavaScript
      gives a meaning of its own, such as [fetch], [alarm], [queue],
      [constructor] or [then]. *)

  val name : ('a, 'b) t -> string
  (** The method's name. *)
end

(** {1 Calling} *)

val call : any -> ('a, 'b) Method.t -> 'a -> 'b Lwt.t
(** [call stub m arg] calls the method [m] of [stub], a service binding or
    a Durable Object stub, with [arg]. If the method fails, for instance
    because its OCaml implementation raised an exception, the promise
    fails with [Cloudflare_lwt.Error (Runtime msg)], where [msg] is the
    method's error message, which names the exception. *)

val call_js : any -> string -> any array -> any Lwt.t
(** [call_js stub name args] calls the method [name] with the JavaScript
    values [args], and returns its JavaScript result. It is for methods
    whose types jsont cannot describe. *)

(** {1 Implementing} *)

type 'ctx handler
(** The implementation of a method, which receives a context of type
    ['ctx] besides its argument: the Worker's environment and execution
    context for a Worker's method, nothing for a Durable Object's. *)

val implement : ('a, 'b) Method.t -> ('ctx -> 'a -> 'b Lwt.t) -> 'ctx handler
(** [implement m f] implements the method [m] with [f], which gets the
    context, then the argument. *)

val implement_js : string -> ('ctx -> any array -> any Lwt.t) -> 'ctx handler
(** [implement_js name f] implements the method [name] with JavaScript
    arguments and result. Raises [Invalid_argument] for a name that
    {!Method.v} refuses. *)

val name : _ handler -> string
(** The name of the method that a handler implements. *)

val dispatch : 'ctx handler -> 'ctx -> any array -> any
(** [dispatch h ctx args] runs the method for a call from JavaScript with
    the arguments [args], and returns a JavaScript promise of its result.
    If the method fails, the promise is rejected with a JavaScript error
    whose message names the exception. It is for libraries that export
    methods to JavaScript, such as [Cloudflare_durable_object]. *)
