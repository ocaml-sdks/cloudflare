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
    ([Kv.t = Cloudflare_worker.Kv.t], ...), so the typed environments of
    [cloudflare-gen-env] work as they are. Failures raise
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

end
(** As Eio flows: [Cloudflare_worker_eio_flow]. *)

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
  val send_json : t -> 'a Jsont.t -> 'a -> unit
  val json : 'a Jsont.t -> message -> 'a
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

(** {1 TCP sockets}

    [Cloudflare_socket] in direct style; see there for the details. As an
    Eio flow: [Cloudflare_worker_eio_flow]. *)
module Socket : sig
  type t = Cloudflare_socket.t
  type secure_transport = Cloudflare_socket.secure_transport
  type info = Cloudflare_socket.info = { remote_address : string option; local_address : string option }

  val connect : ?secure_transport:secure_transport -> ?allow_half_open:bool -> string -> t

  val connect_to :
    ?secure_transport:secure_transport -> ?allow_half_open:bool -> hostname:string -> port:int -> unit -> t

  val opened : t -> info
  val closed : t -> unit
  val secure_transport : t -> secure_transport
  val upgraded : t -> bool
  val read : t -> string option
  val read_all : t -> string
  val readable : t -> Stream.t
  val write : t -> string -> unit
  val close_write : t -> unit
  val close : t -> unit
  val start_tls : ?expected_server_hostname:string -> t -> t

  val to_any : t -> Js_of_ocaml.Js.Unsafe.any
  val of_any : Js_of_ocaml.Js.Unsafe.any -> t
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

(** Service bindings ([Cloudflare_worker.Service]) in direct style. *)
module Service : sig
  type t = Cloudflare_worker.Service.t

  val of_env : env -> string -> t
  val fetch : t -> request -> response
  val call : t -> ('a, 'b) Cloudflare_rpc.Method.t -> 'a -> 'b
  val call_js : t -> string -> Js_of_ocaml.Js.Unsafe.any array -> Js_of_ocaml.Js.Unsafe.any
end

(** {1 Bindings} *)

module Kv : sig
  include Cloudflare_kv.Ext with module Io = Io and type t = Cloudflare_worker.Kv.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
end

module R2 : sig
  include Cloudflare_r2.S with module Io = Io and type t = Cloudflare_worker.R2.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  val put_with_metadata : ?content_type:string -> custom_metadata:(string * string) list -> t -> string -> string -> unit
  val custom_metadata : t -> string -> (string * string) list option

  val get_stream : t -> string -> (Cloudflare_r2.info * Stream.t) option
  (** The object's body as a stream (see {!Stream}). *)

  val put_stream : ?content_type:string -> ?length:float -> t -> string -> Stream.t -> unit

  (** {2 Beyond [Cloudflare_r2.S]}

      [Cloudflare_worker.R2]'s object details, ranged and conditional reads, writes
      with options, and multipart uploads, in direct style; see there for
      the details. *)

  type checksums = Cloudflare_worker.R2.checksums = {
    md5 : string option;
    sha1 : string option;
    sha256 : string option;
    sha384 : string option;
    sha512 : string option;
  }

  type http_metadata = Cloudflare_worker.R2.http_metadata = {
    content_type : string option;
    content_language : string option;
    content_disposition : string option;
    content_encoding : string option;
    cache_control : string option;
    cache_expiry : float option;
  }

  val http_metadata :
    ?content_type:string ->
    ?content_language:string ->
    ?content_disposition:string ->
    ?content_encoding:string ->
    ?cache_control:string ->
    ?cache_expiry:float ->
    unit ->
    http_metadata

  type range = Cloudflare_worker.R2.range = Bytes of { offset : float; length : float option } | Suffix of float

  type object_info = Cloudflare_worker.R2.object_info = {
    key : string;
    version : string;
    size : float;
    etag : string;
    http_etag : string;
    uploaded : float;
    storage_class : string;
    checksums : checksums;
    http_metadata : http_metadata;
    custom_metadata : (string * string) list;
    range : range option;
  }

  val to_info : object_info -> Cloudflare_r2.info
  val head_object : t -> string -> object_info option

  type conditional = Cloudflare_worker.R2.conditional

  val conditional :
    ?etag_matches:string ->
    ?etag_does_not_match:string ->
    ?uploaded_before:float ->
    ?uploaded_after:float ->
    ?seconds_granularity:bool ->
    unit ->
    conditional

  type 'body read = 'body Cloudflare_worker.R2.read = Body of object_info * 'body | Precondition_failed of object_info | Missing

  val get_object : ?range:range -> ?only_if:conditional -> t -> string -> string read
  val get_object_stream : ?range:range -> ?only_if:conditional -> t -> string -> Stream.t read

  type checksum = Cloudflare_worker.R2.checksum =
    | Md5 of string
    | Sha1 of string
    | Sha256 of string
    | Sha384 of string
    | Sha512 of string

  val put_object :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?checksum:checksum ->
    ?storage_class:string ->
    ?only_if:conditional ->
    t ->
    string ->
    string ->
    object_info option

  val put_object_stream :
    ?http_metadata:http_metadata ->
    ?custom_metadata:(string * string) list ->
    ?checksum:checksum ->
    ?storage_class:string ->
    ?only_if:conditional ->
    ?length:float ->
    t ->
    string ->
    Stream.t ->
    object_info option

  module Multipart : sig
    type upload = Cloudflare_worker.R2.Multipart.upload
    type part = Cloudflare_worker.R2.Multipart.part = { part_number : int; etag : string }

    val create :
      ?http_metadata:http_metadata -> ?custom_metadata:(string * string) list -> ?storage_class:string -> t -> string -> upload

    val resume : t -> string -> string -> upload
    val key : upload -> string
    val upload_id : upload -> string
    val upload_part : upload -> int -> string -> part
    val upload_part_stream : ?length:float -> upload -> int -> Stream.t -> part
    val complete : upload -> part list -> object_info
    val abort : upload -> unit
  end
end

module D1 : sig
  include Cloudflare_d1.S with module Io = Io and type t = Cloudflare_worker.D1.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
end

module Queues : sig
  include Cloudflare_queues.Producer_ext with module Io = Io and type t = Cloudflare_worker.Queues.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
  val send_bytes : ?delay_seconds:int -> t -> string -> unit
end

module Ai : sig
  include Cloudflare_ai.S with module Io = Io and type t = Cloudflare_worker.Ai.t

  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

  val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> (unit -> string option) * (unit -> unit)
  (** [stream_text ai model input] gives a function returning the next
      piece of the generated text, as the model produces it, or [None] at
      the end, and a function to stop it early (it cancels the model's
      stream). *)
end

(** {1 The REST API, from a Worker}

    Over [fetch] ([Cloudflare_lwt]'s fetch backend), with the settings of a
    [Cloudflare_lwt.Client.t], e.g.
    [Cloudflare_lwt.Client.from_env ~getenv:(Cloudflare_worker.var env) ()]. *)

module Runner : Cloudflare_runtime.RUNNER with module Io = Io and type client = Cloudflare_lwt.Client.t

val run_op : Cloudflare_lwt.Client.t -> 'a Cloudflare_runtime.op -> 'a
(** Run any generated operation. *)

module Rest : sig
  module Kv : sig
    include Cloudflare_services_rest.Kv.S with module Io = Io and type client := Cloudflare_lwt.Client.t
  end

  module R2 : sig
    include Cloudflare_services_rest.R2.S with module Io = Io and type client := Cloudflare_lwt.Client.t

    val get_stream : t -> string -> (Cloudflare_r2.info * Stream.t) option
    (** The object's body as it arrives, as a JS stream (as [R2.get_stream];
        e.g. to send as a response); [None] if there is no such object.
        Cancelling the stream closes the download. *)

    val put_stream : ?content_type:string -> ?length:int -> t -> string -> Stream.t -> unit
    (** Store an object from a JS stream (e.g. a request's body), without
        holding it in memory. Pass [length] if known (sent as
        [Content-Length]). *)
  end

  module D1 : sig
    include Cloudflare_services_rest.D1.S with module Io = Io and type client := Cloudflare_lwt.Client.t
  end

  module Queues : sig
    include Cloudflare_services_rest.Queues.S with module Io = Io and type client := Cloudflare_lwt.Client.t
  end

  module Ai : sig
    include Cloudflare_services_rest.Ai.S with module Io = Io and type client := Cloudflare_lwt.Client.t

    val stream_text : t -> string -> Cloudflare_ai.Text_generation.input -> (unit -> string option) * (unit -> unit)
    (** As [Ai.stream_text], reading the response body as it arrives; the
        second function closes the download. *)
  end
end
