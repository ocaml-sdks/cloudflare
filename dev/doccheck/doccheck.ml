let () =
  let spec = Yojson.Safe.from_file Sys.argv.(1) in
  let out = open_out Sys.argv.(2) in
  let n = ref 0 and attrs = ref 0 in
  let rec walk = function
    | `Assoc l ->
        List.iter
          (fun (k, v) ->
            match (k, v) with
            | ("description" | "summary"), `String s -> (
                match Openapi_gen.Markdown_odoc.convert s with
                | None -> ()
                | Some d ->
                    incr n;
                    if Openapi_gen.Markdown_odoc.comment_safe d then
                      Printf.fprintf out "val d%d : unit\n(** %s *)\n\n" !n d
                    else (
                      incr attrs;
                      Printf.fprintf out "val d%d : unit [@@ocaml.doc %S]\n\n"
                        !n d))
            | _ -> walk v)
          l
    | `List l -> List.iter walk l
    | _ -> ()
  in
  walk spec;
  close_out out;
  Printf.printf "%d doc strings (%d as attributes)\n" !n !attrs
