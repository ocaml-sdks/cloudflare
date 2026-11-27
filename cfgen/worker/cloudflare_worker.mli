(** Writing a Cloudflare Worker in OCaml.

    {[
      let () =
        Cloudflare_worker.run
          ~fetch:(fun req env _ctx ->
            Lwt.return (Cloudflare_worker.Response.text ("Hello from " ^ Cloudflare_worker.Request.path req)))
          ()
    ]}

    Build the program with js_of_ocaml or wasm_of_ocaml, then turn the
    output into a Worker with [worker-bundle] (see [cfgen/worker/bundle]),
    which adds the JavaScript entry point and the wasm_of_ocaml loader shim. *)

open Js_of_ocaml

type request = Fetch.request Js.t
type response = Fetch.response Js.t

type env = Js.Unsafe.any
(** The Worker's bindings ([env]). [cfgen-env] generates typed accessors
    from the wrangler configuration. *)

type ctx
(** The execution context. *)

val wait_until : ctx -> unit Lwt.t -> unit
(** Keep the Worker alive until the thread terminates, after the response
    has been sent. Failures are logged. *)

module Request : sig
  val url : request -> string
  val meth : request -> string
  val path : request -> string
  val query : request -> string -> string option
  val header : request -> string -> string option
  val body : request -> string Lwt.t  (** The body, as bytes. *)
  val body_stream : request -> Cloudflare_stream.t option  (** The body, as a stream ([None] if no body). *)
  val json : 'a Jsont.t -> request -> 'a Lwt.t  (** Fails with [Failure] if undecodable. *)
end

module Response : sig
  val make : ?status:int -> ?headers:(string * string) list -> string -> response
  (** A response whose body is the given bytes. *)

  val text : ?status:int -> ?headers:(string * string) list -> string -> response
  (** [Content-Type: text/plain; charset=utf-8]. *)

  val json : ?status:int -> ?headers:(string * string) list -> 'a Jsont.t -> 'a -> response

  val stream : ?status:int -> ?headers:(string * string) list -> Cloudflare_stream.t -> response
  (** A streamed body: sent as it is read, not held in memory. *)
end

val var : env -> string -> string option
(** A plain-text variable or secret of the environment. *)

type scheduled_event = { cron : string; scheduled_time : float  (** ms since the epoch *) }

val run :
  ?fetch:(request -> env -> ctx -> response Lwt.t) ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit Lwt.t) ->
  unit ->
  unit
(** Register the handlers; call once, at the end of initialisation. An
    exception escaping [fetch] is logged and answered with a 500. *)
