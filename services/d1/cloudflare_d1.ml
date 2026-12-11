type param =
  | Null
  | Int of int
  | Float of float
  | Text of string
  | Bool of bool

type meta = {
  changes : float;
  last_row_id : float;
  rows_read : float;
  rows_written : float;
  duration : float;
}

let meta_jsont =
  let num name f obj =
    Jsont.Object.mem name
      (Jsont.option Jsont.number)
      ~dec_absent:None
      ~enc:(fun m -> Some (f m))
      obj
  in
  let v = Option.value ~default:0. in
  Jsont.Object.map ~kind:"D1 meta"
    (fun changes last_row_id rows_read rows_written duration ->
      {
        changes = v changes;
        last_row_id = v last_row_id;
        rows_read = v rows_read;
        rows_written = v rows_written;
        duration = v duration;
      })
  |> num "changes" (fun m -> m.changes)
  |> num "last_row_id" (fun m -> m.last_row_id)
  |> num "rows_read" (fun m -> m.rows_read)
  |> num "rows_written" (fun m -> m.rows_written)
  |> num "duration" (fun m -> m.duration)
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

module type S = sig
  module Io : Cloudflare_runtime.IO

  type t

  val all : ?params:param list -> t -> 'a Jsont.t -> string -> 'a list Io.t
  val first : ?params:param list -> t -> 'a Jsont.t -> string -> 'a option Io.t
  val run : ?params:param list -> t -> string -> meta Io.t
  val batch : t -> (string * param list) list -> meta list Io.t
end
