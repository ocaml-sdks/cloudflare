(** D1 (serverless SQLite), with one interface for both ways of reaching it:
    [D1_binding] (cfgen.d1.binding), over a D1 binding inside a Worker, and
    [D1_rest] (cfgen.d1.rest), over the Cloudflare REST API, anywhere.

    Rows are decoded with jsont codecs: a row is a JSON object whose
    members are the result columns. Failures (including SQL errors) are Lwt
    failures with exception [Cloudflare_lwt.Error]. *)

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
  type t
  (** A database. *)

  val all : ?params:param list -> t -> 'a Jsont.t -> string -> 'a list Lwt.t
  (** [all db row sql]: all the rows of a query, decoded with [row]. *)

  val first : ?params:param list -> t -> 'a Jsont.t -> string -> 'a option Lwt.t
  (** The first row, if any. *)

  val run : ?params:param list -> t -> string -> meta Lwt.t
  (** A statement without results (or whose results are ignored). *)

  val batch : t -> (string * param list) list -> meta list Lwt.t
  (** Several statements, in one transaction: all or nothing. *)
end
