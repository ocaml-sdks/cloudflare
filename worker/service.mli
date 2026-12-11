(** Calling another Worker through a service binding.

    A {b service binding} connects a Worker to another Worker, or to
    itself, without going through the public Internet. The caller can send
    requests to the other Worker's [fetch] handler with {!fetch}, and call
    its RPC methods with {!call}. An OCaml Worker defines its methods with
    [Cloudflare_worker.run ~methods]; a JavaScript Worker, with the methods
    of its [WorkerEntrypoint] class.

    {[
      let greet = Cloudflare_rpc.Method.v "greet" Jsont.string Jsont.string

      let ask_greeter env =
        let open Lwt.Syntax in
        let greeter = Cloudflare_worker.Service.of_env env "GREETER" in
        let+ greeting = Cloudflare_worker.Service.call greeter greet "Ada" in
        Cloudflare_worker.Response.text greeting
    ]}

    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/durable_objects.html}RPC,
    Durable Objects, Workflows and Containers} shows both sides, and typed
    calls to Workers written in TypeScript. *)

type t
(** A service binding. *)

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "GREETER"] is the service bound as [GREETER] in the
    Worker's environment. Nothing is checked until the first call. *)

val fetch :
  t ->
  Js_of_ocaml.Fetch.request Js_of_ocaml.Js.t ->
  Js_of_ocaml.Fetch.response Js_of_ocaml.Js.t Lwt.t
(** [fetch s req] sends [req], a {!Cloudflare_worker.request}, to the other
    Worker's [fetch] handler, and returns its
    {!Cloudflare_worker.response}. The URL of [req] must be a full URL,
    with a host name. *)

val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b Lwt.t
(** [call s m arg] calls the method [m] of the other Worker with [arg]. If
    the method fails, for instance because its OCaml implementation raised
    an exception, the promise fails with [Cloudflare_lwt.Error (Runtime
    msg)], where [msg] is the method's error message. *)

val call_js :
  t ->
  string ->
  Js_of_ocaml.Js.Unsafe.any array ->
  Js_of_ocaml.Js.Unsafe.any Lwt.t
(** [call_js s name args] calls the method [name] of the other Worker with
    the JavaScript values [args], and returns its JavaScript result. It is
    for methods whose types jsont cannot describe. *)

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
(** The binding, as a JavaScript value. *)

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** [of_any v] is the JavaScript service binding [v], for instance one that
    JavaScript code hands over. Nothing is checked. *)
