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
  ?methods:(env * ctx) Cloudflare_rpc.handler list ->
  ?scheduled:(scheduled_event -> env -> ctx -> unit) ->
  ?queue:(Queue_batch.t -> env -> ctx -> unit) ->
  unit ->
  unit
(** Like [Cloudflare_worker.run], with handlers in direct style, each run
    in a new group of fibers. [methods]: RPC methods of the Worker, made
    with {!Rpc.implement}. *)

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

(** {1 Requests, responses, streams} *)

(** [Cloudflare_worker.Request], with direct-style [body] and [json]. *)
module Request : sig
  type t = request

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  val make : ?meth:string -> ?headers:(string * string) list -> ?body:string -> string -> request
  val url : request -> string
  val meth : request -> string
  val path : request -> string
  val query : request -> string -> string option
  val header : request -> string -> string option
  val body : request -> string
  val body_stream : request -> Cloudflare_stream.t option
  val json : 'a Jsont.t -> request -> 'a
end

(** [Cloudflare_worker.Response], with a direct-style [body]. *)
module Response : sig
  type t = response

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
  val make : ?status:int -> ?headers:(string * string) list -> string -> response
  val text : ?status:int -> ?headers:(string * string) list -> string -> response
  val json : ?status:int -> ?headers:(string * string) list -> 'a Jsont.t -> 'a -> response
  val stream : ?status:int -> ?headers:(string * string) list -> Cloudflare_stream.t -> response
  val websocket : ?headers:(string * string) list -> Cloudflare_worker.Websocket.t -> response
  val clone : response -> response
  val status : response -> int
  val header : response -> string -> string option
  val body : response -> string
  val body_stream : response -> Cloudflare_stream.t option
end

(** JavaScript streams ([Cloudflare_stream.t]) in direct style. *)
module Stream : sig
  type t = Cloudflare_stream.t

  val reader : t -> unit -> string option
  (** [reader s] locks [s] and gives a function returning its next chunk,
      or [None] at the end. *)

  val iter : (string -> unit) -> t -> unit
  val fold : ('acc -> string -> 'acc) -> 'acc -> t -> 'acc
  val to_string : t -> string

  val of_chunks : (unit -> string option) -> t
  (** A stream whose chunks come from [next ()], called (in a new group of
      fibers) each time the consumer wants more, until [None]. An
      exception errors the stream. *)

  val to_source : t -> Eio.Flow.source_ty Eio.Resource.t
  (** The stream as an Eio flow. *)

  val of_source : _ Eio.Flow.source -> t
  (** An Eio flow as a stream (read 64 KiB at a time, as it is consumed). *)

  val new_buffer : int -> Cstruct.t
  val buffer_to_string : Cstruct.t -> int -> string
  (** [Cstruct.create] and [Cstruct.to_string ~len] without cstruct's C
      primitives, which wasm_of_ocaml lacks (cstruct only implements them
      in JavaScript, for js_of_ocaml): under wasm_of_ocaml, code that uses
      Eio's buffers must avoid [Cstruct.create], [blit] and
      [to_string]. *)
end

(** WebSockets ([Cloudflare_worker.Websocket]) with direct-style event
    handlers, each event run in a new group of fibers. *)
module Websocket : sig
  type t = Cloudflare_worker.Websocket.t
  type message = Cloudflare_worker.Websocket.message = Text of string | Binary of string

  type ready_state = Cloudflare_worker.Websocket.ready_state = Connecting | Open | Closing | Closed

  type close_event = Cloudflare_worker.Websocket.close_event = { code : int; reason : string; was_clean : bool }

  val pair : unit -> t * t
  val accept : t -> unit
  val send : t -> message -> unit
  val close : ?code:int -> ?reason:string -> t -> unit
  val ready_state : t -> ready_state
  val on_message : t -> (message -> unit) -> unit
  val on_close : t -> (close_event -> unit) -> unit
  val on_error : t -> (string -> unit) -> unit
  val set_attachment : t -> 'a Jsont.t -> 'a -> unit
  val attachment : t -> 'a Jsont.t -> 'a option
  val of_response : response -> t option

  val connect : ?headers:(string * string) list -> ?fetch:(request -> response) -> string -> t
  (** [fetch] defaults to {!val-fetch}; e.g. a Durable Object's
      [Stub.fetch]. *)
end

(** The Cache API ([Cloudflare_worker.Cache]) in direct style. *)
module Cache : sig
  type t = Cloudflare_worker.Cache.t

  val default : unit -> t
  val open_ : string -> t
  val match_ : ?ignore_method:bool -> t -> request -> response option
  val put : t -> request -> response -> unit
  val delete : ?ignore_method:bool -> t -> request -> bool
end

(** {1 RPC and service bindings} *)

module Rpc : sig
  module Method = Cloudflare_rpc.Method

  val implement : ('a, 'b) Method.t -> ('ctx -> 'a -> 'b) -> 'ctx Cloudflare_rpc.handler
  (** A method, run in a new group of fibers for each call. *)

  val implement_js : string -> ('ctx -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any) -> 'ctx Cloudflare_rpc.handler
  val call : Js_of_ocaml.Js.Unsafe.any -> ('a, 'b) Method.t -> 'a -> 'b
  val call_js : Js_of_ocaml.Js.Unsafe.any -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
end

(** Service bindings ([Service_binding]) in direct style. *)
module Service : sig
  type t = Service_binding.t

  val of_env : env -> string -> t
  val fetch : t -> request -> response
  val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b
  val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
end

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

  val get_stream : t -> string -> (Cloudflare_r2.info * Stream.t) option
  (** The object's body as a stream (see {!Stream}). *)

  val put_stream : ?content_type:string -> ?length:float -> t -> string -> Stream.t -> unit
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

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> unit -> string option
  (** [stream_text ai model input] gives a function returning the next
      piece of the generated text, as the model produces it, or [None] at
      the end. *)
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

    val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> unit -> string option
    (** As [Ai.stream_text], reading the response body as it arrives. *)
  end
end
