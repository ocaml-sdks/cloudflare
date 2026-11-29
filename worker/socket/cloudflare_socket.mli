(** Outgoing TCP connections from a Worker ([connect] from
    [cloudflare:sockets]), with Lwt: e.g. to a database, or to Hyperdrive
    ([Cloudflare_worker_bindings.Hyperdrive.connect]).

    {[
      let s = Cloudflare_socket.connect "db.example.com:5432" in
      let* () = Cloudflare_socket.write s request in
      let* reply = Cloudflare_socket.read s in
      ...
      Cloudflare_socket.close s
    ]}

    Bytes are OCaml strings. Failures are [Cloudflare_lwt.Error (Runtime
    message)], with the runtime's message. Connecting returns at once: a
    connection failure (refused, unreachable) is the failure of {!opened}
    and {!closed}, with the reason (e.g. locally ["proxy request failed,
    cannot connect to the specified address"]); reads then fail with
    ["Stream was cancelled."], and writes with the reason.

    Like other I/O objects, a socket belongs to the request (or other
    event) that opened it, and none can be opened during initialisation.
    On Cloudflare, connections to port 25 and to Cloudflare's own IP
    addresses are not allowed. *)

type t

type secure_transport =
  [ `Off  (** Plain TCP. *)
  | `On  (** TLS from the start. *)
  | `Starttls  (** Plain TCP, upgraded later with {!start_tls}. *) ]

val connect : ?secure_transport:secure_transport -> ?allow_half_open:bool -> string -> t
(** [connect "host:port"] opens a connection ([host] is a name or an IP
    address; an IPv6 address is in brackets, e.g. ["[::1]:5432"]).

    - [secure_transport]: [`Off] by default.
    - [allow_half_open]: [false] by default: when the remote end closes
      its side, the runtime closes this one too. With [true], this side
      stays open until {!close_write} or {!close}.

    Raises [Cloudflare_lwt.Error (Runtime _)] if the address is invalid
    (e.g. ["Specified address is missing port."]). *)

val connect_to :
  ?secure_transport:secure_transport -> ?allow_half_open:bool -> hostname:string -> port:int -> unit -> t
(** {!connect}, with the host and port apart. *)

(** {1 State} *)

type info = {
  remote_address : string option;  (** E.g. ["192.0.2.1:5432"]. *)
  local_address : string option;  (** Not given by local workerd. *)
}

val opened : t -> info Lwt.t
(** Resolved once the connection is established (and, with [`On], the TLS
    handshake done). Fails if the connection cannot be established. *)

val closed : t -> unit Lwt.t
(** Resolved when the socket is closed (by {!close}, or once both sides
    are closed); fails if the connection fails. *)

val secure_transport : t -> secure_transport

val upgraded : t -> bool
(** Whether this socket was upgraded by {!start_tls} (and is unusable: use
    the socket it returned). It becomes [true] once the upgrade has
    happened, not right after the call. *)

(** {1 Reading} *)

val read : t -> string option Lwt.t
(** The next chunk of bytes, as they arrive (of any size), or [None] at
    the end of the stream, once the remote end has closed its side (and
    afterwards). One read at a time. *)

val read_all : t -> string Lwt.t
(** The rest of the stream, until the remote end closes its side. *)

val readable : t -> Cloudflare_stream.t
(** The incoming bytes as a JS stream, e.g. to pass along as a response
    body: the socket's own stream, or, after {!read}, a stream of the rest
    (what {!read} has returned is not in it). Once [readable] is read
    from, {!read} can't be used. *)

(** {1 Writing} *)

val write : t -> string -> unit Lwt.t
(** Resolved once the bytes are handed to the network. Writes are sent in
    order, so they need not be awaited one by one; a failure fails the
    next ones too. *)

val close_write : t -> unit Lwt.t
(** Close the writing side, once the pending writes are sent (a half
    close: the remote end reads the end of its stream, and may still send
    data). *)

val close : t -> unit Lwt.t
(** Close both sides at once. A pending read fails (["This socket has
    been closed."]), and so do later reads and writes. {!closed} is then
    resolved. *)

(** {1 TLS} *)

val start_tls : ?expected_server_hostname:string -> t -> t
(** Upgrade a connection opened with [`Starttls] to TLS (e.g. once a
    protocol's plain-text negotiation is done) and return the new socket;
    the old one becomes unusable. The server's certificate is checked
    against [expected_server_hostname] (the connection's host name by
    default). Raises [Cloudflare_lwt.Error (Runtime _)] if the socket was
    not opened with [`Starttls], or [start_tls] was already called on it.

    A failed TLS handshake fails the reads and
    writes with ["internal error; reference = …"]; the reason (e.g. an
    invalid certificate) is only in the Worker's logs.

    Local workerd logs that [expected_server_hostname] is unsupported, but
    uses it for the certificate check. The runtime also has an error for
    it (["The expectedServerHostname option is not currently supported in
    startTls."]), so it may be refused elsewhere, raising
    [Cloudflare_lwt.Error]. *)

(** {1 JS values} *)

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
(** The runtime's [Socket] object. *)

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** A [Socket] object, e.g. from a JS library. [of_any (to_any s)] is
    another wrapper, which does not share [s]'s reader and writer: don't
    read or write through both. *)
