(* cloudflare-gen-workers RUNTIME.json BINDINGS.json OUTDIR: see Workers_emit. *)

let () =
  match Sys.argv with
  | [| _; runtime; bindings; outdir |] ->
      let decls =
        Cloudflare_gen.Ts_schema.list "decls" (Yojson.Safe.from_file runtime)
      in
      let externals, bindings =
        Cloudflare_gen.Workers_emit.config (Yojson.Safe.from_file bindings)
      in
      List.iter
        (fun b ->
          let modname, mli, ml, report =
            Cloudflare_gen.Workers_emit.generate ~decls ~externals b
          in
          let write f s =
            Out_channel.with_open_bin (Filename.concat outdir f) (fun oc ->
                output_string oc s)
          in
          write (modname ^ ".mli") mli;
          write (modname ^ ".ml") ml;
          print_endline report)
        bindings
  | _ ->
      prerr_endline
        "usage: cloudflare-gen-workers RUNTIME.json BINDINGS.json OUTDIR";
      exit 2
