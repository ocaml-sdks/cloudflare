(** D1 (serverless SQLite), with one interface for both ways of reaching it:
    [Cloudflare_worker.D1] (cloudflare-worker), over a D1 binding inside a
    Worker, and [Cloudflare_services_lwt.D1] / [Cloudflare_services_eio.D1] /
    [Cloudflare_services_async.D1], over the Cloudflare REST API, anywhere.

    Rows are decoded with jsont codecs: a row is a JSON object whose
    members are the result columns. Failures (including SQL errors) are
    failures of [Io] with exception {!Cloudflare_runtime.Error}. *)

type param = Null | Int of int | Float of float | Text of string | Bool of bool
(** Query parameters, for [?] placeholders. [Bool] is stored as 0/1. *)

type meta = {
  changes : float;  (** Rows modified. *)
  last_row_id : float;
  rows_read : float;
  rows_written : float;
  duration : float;  (** ms, inside the database *)
}
(** Numbers are floats: row ids may exceed a wasm_of_ocaml [int]. *)

val meta_jsont : meta Jsont.t

module type S = sig
  module Io : Cloudflare_runtime.IO
  (** E.g. [Cloudflare_lwt.Io] for the Lwt implementations. *)

  type t
  (** A database. *)

  val all : ?params:param list -> t -> 'a Jsont.t -> string -> 'a list Io.t
  (** [all db row sql]: all the rows of a query, decoded with [row]. *)

  val first : ?params:param list -> t -> 'a Jsont.t -> string -> 'a option Io.t
  (** The first row, if any. *)

  val run : ?params:param list -> t -> string -> meta Io.t
  (** A statement without results (or whose results are ignored). *)

  val batch : t -> (string * param list) list -> meta list Io.t
  (** Several statements, in one transaction: all or nothing. *)
end
