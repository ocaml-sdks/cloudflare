(** Outgoing TCP connections from a Worker, with Lwt.

    A Worker can open TCP connections, for instance to a database, with
    the runtime's [connect], from [cloudflare:sockets]. Bytes are OCaml
    strings. This function sends a request and reads the answer until the
    server closes the connection:
    {[
      let ask ~host request =
        let open Lwt.Syntax in
        let s = Cloudflare_socket.connect (host ^ ":7") in
        let* () = Cloudflare_socket.write s request in
        let* () = Cloudflare_socket.close_write s in
        let* answer = Cloudflare_socket.read_all s in
        let+ () = Cloudflare_socket.close s in
        answer
    ]}

    {!connect} returns at once, before the connection is established. If
    the connection then fails, refused or unreachable, {!opened} and
    {!closed} fail with the reason, such as ["proxy request failed, cannot
    connect to the specified address"] in [wrangler dev]. Reads then fail with ["Stream was
    cancelled."], and writes with the reason. All failures are
    [Cloudflare_lwt.Error (Runtime msg)], with the runtime's message.

    A socket belongs to the request, or other event, that opened it, and
    none can be opened during initialisation. Cloudflare does not allow
    connections to port 25, nor to Cloudflare's own IP addresses.
    [Cloudflare_worker_bindings.Hyperdrive.connect] gives a socket
    connected to a database through Hyperdrive. *)

type t
(** A connection. *)

type secure_transport =
  [ `Off  (** Plain TCP. *)
  | `On  (** TLS from the start. *)
  | `Starttls  (** Plain TCP, upgraded to TLS later with {!start_tls}. *) ]
(** Whether a connection uses TLS. *)

val connect :
  ?secure_transport:secure_transport -> ?allow_half_open:bool -> string -> t
(** [connect "host:port"] opens a connection to [port] on [host], a host
    name or an IP address. An IPv6 address goes in brackets, as in
    ["[::1]:5432"].

    - [secure_transport] is [`Off] by default.
    - With [allow_half_open] [false], the default, the runtime closes this
      side of the connection when the server closes its side. With [true],
      this side stays open until {!close_write} or {!close}.

    Raises [Cloudflare_lwt.Error (Runtime msg)] if the address is invalid,
    such as ["Specified address is missing port."]. Raises
    [Invalid_argument] in a program that [worker-bundle] did not bundle,
    since the bundle's entry point provides [connect]. *)

val connect_to :
  ?secure_transport:secure_transport ->
  ?allow_half_open:bool ->
  hostname:string ->
  port:int ->
  unit ->
  t
(** As {!connect}, with the host and the port apart. *)

(** {1 State} *)

type info = {
  remote_address : string option;
      (** The server's address, such as ["192.0.2.1:5432"]. *)
  local_address : string option;
      (** This side's address. [wrangler dev] does not give it. *)
}
(** The addresses of an established connection. *)

val opened : t -> info Lwt.t
(** Resolves once the connection is established, and with [`On] once the
    TLS handshake is done. Fails if the connection cannot be
    established. *)

val closed : t -> unit Lwt.t
(** Resolves when the socket is closed, by {!close} or once both sides are
    closed. Fails if the connection fails. *)

val secure_transport : t -> secure_transport
(** The [secure_transport] that the socket was opened with. *)

val upgraded : t -> bool
(** Whether {!start_tls} has upgraded this socket, which can then no
    longer be used: the socket that {!start_tls} returned replaces it.
    This becomes [true] once the upgrade has happened, which is some time
    after the call to {!start_tls}. *)

(** {1 Reading} *)

val read : t -> string option Lwt.t
(** The next chunk of bytes, of any size, as it arrives, or [None] once the
    server has closed its side, at every read from then on. Only one read
    may be in progress at a time. *)

val read_all : t -> string Lwt.t
(** Reads everything until the server closes its side. *)

val readable : t -> Cloudflare_stream.t
(** The incoming bytes, as a stream, to pass on as a response body, for
    instance. After {!read}, the stream holds the bytes that {!read} has
    not returned yet. Once the stream is read from, {!read} can no longer
    be used. *)

(** {1 Writing} *)

val write : t -> string -> unit Lwt.t
(** [write s bytes] sends [bytes], and resolves once they are handed to the
    network. Writes are sent in order, so one need not wait for a write
    before starting the next. When a write fails, the later ones fail
    too. *)

val close_write : t -> unit Lwt.t
(** Closes the writing side of the connection, once the pending writes are
    sent. The server sees the end of its input, and can still answer. *)

val close : t -> unit Lwt.t
(** Closes both sides at once. A read in progress fails, with ["This socket
    has been closed."], and so do later reads and writes. {!closed} then
    resolves. *)

(** {1 TLS} *)

val start_tls : ?expected_server_hostname:string -> t -> t
(** [start_tls s] upgrades [s], opened with [`Starttls], to TLS, once a
    protocol's plain-text negotiation is done, for instance. It returns
    the new socket, to use from then on in place of [s]. The server's
    certificate is checked against [expected_server_hostname], by default
    the host name that [s] connected to. Raises
    [Cloudflare_lwt.Error (Runtime msg)] if [s] was not opened with
    [`Starttls], or if [start_tls] was already called on it.

    When the TLS handshake fails, reads and writes fail with ["internal
    error; reference = ..."], and the reason, such as an invalid
    certificate, is only in the Worker's logs. Cloudflare may refuse
    [expected_server_hostname], which [wrangler dev] accepts, and raise
    [Cloudflare_lwt.Error]. *)

(** {1 JavaScript values} *)

val to_any : t -> Js_of_ocaml.Js.Unsafe.any
(** The runtime's [Socket] object. *)

val of_any : Js_of_ocaml.Js.Unsafe.any -> t
(** [of_any v] is the [Socket] object [v], such as one that a JavaScript
    library opened. [of_any (to_any s)] is a new value, which does not
    share the reading and writing state of [s]: use only one of the
    two. *)
