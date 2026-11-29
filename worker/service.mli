(** Service bindings: calling another Worker (or this one) directly,
    without going through the public Internet.

    The other Worker's [fetch] handler gets {!fetch}'s requests; its RPC
    methods ([Cloudflare_worker.run ~methods] for an OCaml Worker, the
    methods of its [WorkerEntrypoint] for a JS one) are called with
    {!call}. *)

type t

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "NAME"]: the binding [NAME] of the Worker's environment. *)

val fetch : t -> Js_of_ocaml.Fetch.request Js_of_ocaml.Js.t -> Js_of_ocaml.Fetch.response Js_of_ocaml.Js.t Lwt.t
(** Send a request to the other Worker's [fetch] handler (a
    {!Cloudflare_worker.request}, giving a {!Cloudflare_worker.response}). *)

val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b Lwt.t
(** A failure of the method is [Cloudflare_lwt.Error (Runtime _)], with its
    message. *)

val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any Lwt.t

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** E.g. a Worker of a dispatch namespace ([Cloudflare_worker_bindings.Dispatch_namespace.get]). *)
