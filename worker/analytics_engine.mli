(** Writing data points to Workers Analytics Engine, from a Worker.

    {b Workers Analytics Engine} stores data points in a dataset, to be
    queried later with SQL over the REST API. A Worker writes them through
    an Analytics Engine binding. *)

type t
(** A dataset. *)

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t
(** [of_env env "ANALYTICS"] is the dataset bound as [ANALYTICS] in the
    Worker's environment. Nothing is checked until the first call. *)

val write_data_point :
  ?indexes:string list -> ?blobs:string list -> ?doubles:float list -> t -> unit
(** [write_data_point ds ~indexes ~blobs ~doubles] writes one data point.
    It returns at once, and the point is written in the background, so it
    reports no failure of the write itself.

    The values become the columns of the dataset: [indexes] gives [index1],
    [blobs] the strings [blob1] to [blob20], and [doubles] the numbers
    [double1] to [double20]. A point has at most one index, which is the
    key that Analytics Engine samples by. Raises [Cloudflare_lwt.Error] if
    the runtime rejects the point at once, for instance for having two
    indexes. [wrangler dev] accepts any point. *)
