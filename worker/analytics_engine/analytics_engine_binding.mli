(** Workers Analytics Engine: writing data points to a dataset, from a
    Worker. They are queried with SQL, over the REST API. *)

type t

val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t

val write_data_point : ?indexes:string list -> ?blobs:string list -> ?doubles:float list -> t -> unit
(** Write one data point (in the background: it never fails). [indexes]
    (at most one, the sampling key), [blobs] (strings) and [doubles]
    (numbers) become columns [index1], [blob1]…[blob20] and
    [double1]…[double20]. If the runtime rejects the point synchronously
    (e.g. too many indexes), raises [Cloudflare_lwt.Error]; the local
    simulation in [wrangler dev] accepts anything. *)
