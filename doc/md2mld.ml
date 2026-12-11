(* md2mld PACKAGE FILE.md: the odoc page for a guide. Links to the other
   guides (x.md) become references to their pages, in their packages. *)

(* Guide -> (package, page name). All in cloudflare-api, which every
   package depends on: references across packages do not resolve in dune's
   doc builds. *)
let pages =
  List.map
    (fun (md, page) -> (md, ("cloudflare-api", page)))
    [
      ("rest-api", "rest_api");
      ("generator", "generator");
      ("checks", "checks");
      ("services", "services");
      ("workers", "workers");
      ("workers-eio", "workers_eio");
      ("durable-objects", "durable_objects");
      ("generated-bindings", "generated_bindings");
    ]

let () =
  match Sys.argv with
  | [| _; package; file |] ->
      let link dest =
        let path =
          match String.index_opt dest '#' with
          | Some i -> String.sub dest 0 i
          | None -> dest
        in
        let base = Filename.remove_extension (Filename.basename path) in
        if Filename.check_suffix path ".md" then
          Option.map
            (fun (pkg, page) ->
              if pkg = package then "page-" ^ page
              else Printf.sprintf "/%s/page-%s" pkg page)
            (List.assoc_opt base pages)
        else None
      in
      print_string
        (Openapi_gen.Markdown_odoc.page ~link
           (In_channel.with_open_bin file In_channel.input_all))
  | _ ->
      prerr_endline "usage: md2mld PACKAGE FILE.md";
      exit 2
