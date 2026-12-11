(** Workers KV: one interface, implemented through a Worker's binding and
    through the REST API.

    A KV {b namespace} maps keys to values, which are byte strings, each
    with optional JSON metadata and an optional expiration time. A Worker
    reaches a namespace through its binding, [Cloudflare_worker.Kv], and
    any program through the REST API, with [Cloudflare_kv_lwt],
    [Cloudflare_kv_eio] or [Cloudflare_kv_async]. Each
    implements {!module-type:S}, so code written against {!module-type:S}
    runs with any of them.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how.

    KV is eventually consistent. A write is visible at once in the
    location where it was made, but can take up to 60 s to reach the
    others, and a read there can still see the old value.

    A call that fails is a failure of the implementation's [Io], with
    {!Cloudflare_runtime.Error}. *)

type key = {
  name : string;  (** The key itself. *)
  expiration : float option;
      (** When the key expires, in seconds since the epoch, if it does. *)
  metadata : Jsont.json option;
      (** The metadata stored with the value, if any. *)
}
(** A key, as {!S.list} gives it. *)

type page = {
  keys : key list;  (** The keys of the page, in order. *)
  cursor : string option;
      (** The cursor to pass to {!S.list} for the next page, or [None] on
          the last page. *)
}
(** A page of keys. *)

(** {1 The interface} *)

(** What every implementation gives. *)
module type S = sig
  module Io : Cloudflare_runtime.IO
  (** The implementation's I/O library, such as [Cloudflare_lwt.Io] for
      the Lwt implementations, which therefore match
      [S with type 'a Io.t = 'a Lwt.t]. Code that uses only [Io] works
      with any implementation. *)

  type t
  (** A namespace. *)

  val get : t -> string -> string option Io.t
  (** [get kv key] is the value of [key], or [None] if there is none. *)

  val get_with_metadata :
    t -> string -> (string * Jsont.json option) option Io.t
  (** [get_with_metadata kv key] is the value of [key] with its metadata,
      or [None] if there is no value. Over the REST API, the value and the
      metadata are read by two requests, so a write between them can
      mismatch them. *)

  val put :
    ?expiration:float ->
    ?expiration_ttl:int ->
    ?metadata:Jsont.json ->
    t ->
    string ->
    string ->
    unit Io.t
  (** [put kv key value] stores [value] under [key], with its expiration
      and metadata, and replaces any previous value with its expiration
      and metadata.
      - [expiration] is when the key expires, in seconds since the epoch.
        It is rounded down to a whole second.
      - [expiration_ttl] is when the key expires, in seconds from now.

      Cloudflare does not support an expiration less than 60 s away.
      Without either, the key does not expire. [metadata] is any JSON
      value of at most 1024 bytes once serialised. *)

  val delete : t -> string -> unit Io.t
  (** [delete kv key] removes [key]. Deleting a key that does not exist is
      not an error. *)

  val list : ?prefix:string -> ?limit:int -> ?cursor:string -> t -> page Io.t
  (** [list kv] is a page of the keys of [kv], in the order of their
      UTF-8 bytes. [prefix] keeps the keys that start with it. [limit] is
      the largest number of keys in the page, between 10 and 1000, by
      default 1000. [cursor] asks for the page after the one that gave
      it.

      A [limit] out of range fails with [Invalid_argument], since the REST
      API rejects one under 10, and every implementation does the
      same. *)
end

(** {1 More functions, written once over the interface} *)

(** {!module-type:S}, with functions written in terms of it. Every
    implementation in this project has them. *)
module type Ext = sig
  include S

  val get_json : t -> 'a Jsont.t -> string -> 'a option Io.t
  (** [get_json kv codec key] is the value of [key], decoded from JSON with
      [codec], or [None] if there is no value. A value that does not
      decode fails with [Cloudflare_runtime.Error (Runtime msg)]. *)

  val put_json :
    ?expiration:float ->
    ?expiration_ttl:int ->
    ?metadata:Jsont.json ->
    t ->
    'a Jsont.t ->
    string ->
    'a ->
    unit Io.t
  (** [put_json kv codec key v] stores [v] under [key], encoded as JSON
      with [codec]. The optional arguments are those of {!put}. Fails with
      [Invalid_argument] if [v] cannot be encoded. *)

  val fold_keys :
    ?prefix:string -> t -> ('acc -> key -> 'acc Io.t) -> 'acc -> 'acc Io.t
  (** [fold_keys kv f init] calls [f] on each key of [kv], or each that
      starts with [prefix], in order, and requests the pages as it goes. *)
end

(** [Make (K)] adds the functions of {!module-type:Ext} to [K], another
    implementation of {!module-type:S}. *)
module Make (K : S) : Ext with module Io = K.Io and type t = K.t

(**/**)

val check_limit : int option -> unit
(** Raises [Invalid_argument]. *)

val json_of_string : string -> Jsont.json
val json_to_string : Jsont.json -> string
