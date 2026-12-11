(** D1, Cloudflare's SQLite databases: one interface, implemented through
    a Worker's binding and through the REST API.

    A Worker reaches a database through its binding, [Cloudflare_worker.D1],
    and any program through the REST API, with
    [Cloudflare_d1_lwt], [Cloudflare_d1_eio] or
    [Cloudflare_d1_async]. Each implements {!module-type:S}, so
    code written against {!module-type:S} runs with any of them.
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/services.html}Services}
    shows how.

    Rows are decoded with jsont codecs: a row is a JSON object whose
    members are the columns of the result, by name. An SQL integer is a
    JSON number, which a codec can read as a float with [Jsont.number] when
    it may exceed the 31-bit integers of wasm_of_ocaml, as row ids can.

    A call that fails, an SQL error included, is a failure of the
    implementation's [Io], with {!Cloudflare_runtime.Error}. *)

type param =
  | Null
  | Int of int
  | Float of float
  | Text of string
  | Bool of bool
      (** A value for a [?] placeholder of a statement, in order. [Bool] is
    stored as 1 or 0, since SQLite has no booleans. *)

type meta = {
  changes : float;  (** The number of rows that the statement changed. *)
  last_row_id : float;
      (** The row id of the last row that the statement inserted. *)
  rows_read : float;  (** The number of rows that the statement read. *)
  rows_written : float;  (** The number of rows that the statement wrote. *)
  duration : float;
      (** How long the statement ran in the database, in milliseconds. *)
}
(** What D1 says of a statement that ran. The numbers are floats, since
    they can exceed the integers of wasm_of_ocaml. A number that D1 does
    not give is 0. *)

val meta_jsont : meta Jsont.t
(** The codec of D1's [meta] object, as in its responses. *)

(** {1 The interface} *)

(** What every implementation gives. *)
module type S = sig
  module Io : Cloudflare_runtime.IO
  (** The implementation's I/O library, such as [Cloudflare_lwt.Io] for
      the Lwt implementations. Code that uses only [Io] works with any
      implementation. *)

  type t
  (** A database. *)

  val all : ?params:param list -> t -> 'a Jsont.t -> string -> 'a list Io.t
  (** [all db row sql] runs the query [sql], with [params] for its
      placeholders, and decodes each row of its result with [row]. *)

  val first : ?params:param list -> t -> 'a Jsont.t -> string -> 'a option Io.t
  (** [first db row sql] is like {!all}, for the first row of the result,
      or [None] if there is none. *)

  val run : ?params:param list -> t -> string -> meta Io.t
  (** [run db sql] runs the statement [sql], such as an [INSERT], and
      ignores the rows of its result. *)

  val batch : t -> (string * param list) list -> meta list Io.t
  (** [batch db statements] runs the statements, each with its parameters,
      in one transaction: if one fails, none takes effect, and the call
      fails. It gives what D1 says of each statement, in order. *)
end
