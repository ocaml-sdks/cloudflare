(** Cloudflare Workers in direct style, with Eio.

    Handlers are plain functions running in Eio fibers, scheduled by
    eio_js ([js_of_ocaml-eio]). Each request gets its own group of fibers,
    resumed in the request's own context: a fiber woken by another request
    (e.g. through an [Eio.Promise]) still does its I/O on behalf of its
    own request.

    Build with [--effects=cps] or [--effects=double-translation] (JSPI
    cannot work: eio_js resumes fibers from JavaScript callbacks).

    The service implementations here have [Io] = {!Io} (direct style), so
    code written against the service signatures ([Cloudflare_kv.S], ...)
    runs with them unchanged. Their [t]s are those of the Lwt bindings
    ([Kv.t = Kv_binding.t], ...), so the typed environments of
    [cfgen-env] work as they are. Failures raise
    {!Cloudflare_runtime.Error}. *)

open Cloudflare_worker

module Io : Cloudflare_runtime.IO with type 'a t = 'a
(** Direct style. [catch] does not catch [Eio.Cancel.Cancelled]. *)

val run :
  ?fetch:(request -> env -> ctx -> response) ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit) ->
  ?queue:(Queue_batch.t -> env -> ctx -> unit) ->
  unit ->
  unit
(** Like [Cloudflare_worker.run], with handlers in direct style, each run
    in a new group of fibers. *)

val wait_until : ctx -> (unit -> unit) -> unit
(** [wait_until ctx f] runs [f] in a new group of fibers, which the
    Worker keeps running after the response is sent. *)

val fetch : request -> response
(** An outgoing request. *)

val await : 'a Js_of_ocaml.Promise.t -> 'a
(** Wait for a JavaScript promise; a rejection raises
    [Js_of_ocaml_eio.Eio_promise.Rejected]. *)

val await_lwt : 'a Lwt.t -> 'a
(** Wait for an Lwt promise, e.g. to call Lwt code from Eio. *)

val to_lwt : (unit -> 'a) -> 'a Lwt.t
(** [to_lwt f] runs [f] in a new group of fibers, as an Lwt promise (with
    [f]'s exception, if it raises), e.g. to give Eio code to Lwt APIs. *)

(** {1 Bindings} *)

module Kv : sig
  include Cloudflare_kv.S with module Io = Io and type t = Kv_binding.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
end

module R2 : sig
  include Cloudflare_r2.S with module Io = Io and type t = R2_binding.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  val put_with_metadata : ?content_type:string -> custom_metadata:(string * string) list -> t -> string -> string -> unit
  val custom_metadata : t -> string -> (string * string) list option
end

module D1 : sig
  include Cloudflare_d1.S with module Io = Io and type t = D1_binding.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
end

module Queue : sig
  include Cloudflare_queues.Producer with module Io = Io and type t = Queue_binding.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  val send_bytes : ?delay_seconds:int -> t -> string -> unit
end

module Ai : sig
  include Cloudflare_ai.S with module Io = Io and type t = Ai_binding.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
end

(** {1 The REST API, from a Worker}

    Over [fetch] ([Cloudflare_lwt]'s fetch backend), with the default
    retries and timeout. *)

module Runner : Cloudflare_runtime.RUNNER with module Io = Io and type client = unit

val run_op : ?base_url:string -> auth:Cloudflare_runtime.auth -> 'a Cloudflare_runtime.op -> 'a
(** Run any generated operation. *)

module Rest : sig
  module Kv : sig
    include Cloudflare_kv.S with module Io = Io

    val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> namespace_id:string -> unit -> t
  end

  module R2 : sig
    include Cloudflare_r2.S with module Io = Io

    val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> bucket:string -> unit -> t
  end

  module D1 : sig
    include Cloudflare_d1.S with module Io = Io

    val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> database_id:string -> unit -> t
  end

  module Queue : sig
    include Cloudflare_queues.Producer with module Io = Io

    val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> queue_id:string -> unit -> t
  end

  module Ai : sig
    include Cloudflare_ai.S with module Io = Io

    val v : ?base_url:string -> auth:Cloudflare_runtime.auth -> account_id:string -> unit -> t
  end
end
