(** Service bindings: calling another Worker (or this one) directly,
    without going through the public Internet.

    The other Worker's [fetch] handler gets {!fetch}'s requests; its RPC
    methods ([Cloudflare_worker.run ~methods] for an OCaml Worker, the
    methods of its [WorkerEntrypoint] for a JS one) are called with
    {!call}. *)

type t

val of_env : Cloudflare_worker.env -> string -> t

val fetch : t -> Cloudflare_worker.request -> Cloudflare_worker.response Lwt.t

val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b Lwt.t
(** A failure of the method is [Cloudflare_lwt.Error (Runtime _)], with its
    message. *)

val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any Lwt.t

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** E.g. a Worker of a dispatch namespace ([Dispatch_namespace_binding.get]). *)
