(* cfgen SPEC GROUP PREFIX MODULE OUTDIR TITLE
   cfgen --all SPEC OUTDIR      (every x-fern-sdk-group-name; prints a report) *)

let write outdir f s = Out_channel.with_open_bin (Filename.concat outdir f) (fun oc -> output_string oc s)

let one spec group prefix modname outdir title =
  let ((entries, ops, skipped) as ir) = Cfgen.Normalise.run ~spec ~group ~prefix in
  let mli, ml = Cfgen.Emit.generate ~title ~group ir in
  write outdir (modname ^ ".mli") mli;
  write outdir (modname ^ ".ml") ml;
  (entries, ops, skipped)

let all spec outdir =
  let open Cfgen.Normalise in
  let groups = Hashtbl.create 1024 and ungrouped = ref 0 in
  (match member "paths" spec with
  | Some (`Assoc paths) ->
      List.iter
        (fun (_, item) ->
          List.iter
            (fun m ->
              match member m item with
              | Some o -> (
                  match str "x-fern-sdk-group-name" o with
                  | Some g -> Hashtbl.replace groups g ()
                  | None -> incr ungrouped)
              | None -> ())
            methods)
        paths
  | _ -> ());
  let groups = List.sort compare (Hashtbl.fold (fun g () acc -> g :: acc) groups []) in
  let used = ref [] in
  let report = Buffer.create 65536 in
  let totals = Array.make 6 0 in
  let failures = ref [] in
  let skip_reasons = Hashtbl.create 16 in
  List.iter
    (fun group ->
      let modname = String.lowercase_ascii (uniq !used (module_name group)) in
      used := String.capitalize_ascii modname :: !used;
      match one spec group "" modname outdir group with
      | entries, ops, skipped ->
          let opaque =
            List.length (List.filter (fun (e : entry) -> match e.def with Opaque _ -> true | _ -> false) entries)
          in
          totals.(0) <- totals.(0) + 1;
          totals.(1) <- totals.(1) + List.length entries;
          totals.(2) <- totals.(2) + opaque;
          totals.(3) <- totals.(3) + List.length ops;
          totals.(4) <- totals.(4) + List.length skipped;
          List.iter
            (fun s ->
              let r = s.reason in
              Hashtbl.replace skip_reasons r (1 + Option.value ~default:0 (Hashtbl.find_opt skip_reasons r)))
            skipped;
          Printf.bprintf report "%s\t%s\t%d\t%d\t%d\t%d\n" group modname (List.length entries) opaque
            (List.length ops) (List.length skipped)
      | exception e ->
          totals.(5) <- totals.(5) + 1;
          failures := (group, Printexc.to_string e) :: !failures)
    groups;
  write outdir "report.tsv" ("group\tmodule\ttypes\topaque\tops\tskipped\n" ^ Buffer.contents report);
  Printf.printf
    "groups: %d generated, %d failed; operations without a group: %d\n\
     types: %d (%d opaque); operations: %d generated, %d skipped\n"
    totals.(0) totals.(5) !ungrouped totals.(1) totals.(2) totals.(3) totals.(4);
  print_endline "skip reasons:";
  Hashtbl.iter (fun r n -> Printf.printf "  %4d  %s\n" n r) skip_reasons;
  if !failures <> [] then (
    print_endline "generator failures:";
    List.iter (fun (g, e) -> Printf.printf "  %s: %s\n" g e) (List.rev !failures))

let () =
  match Array.to_list Sys.argv with
  | [ _; "--all"; spec; outdir ] -> all (Cfgen.Overrides.apply (Yojson.Safe.from_file spec)) outdir
  | [ _; spec; group; prefix; modname; outdir; title ] ->
      let spec = Cfgen.Overrides.apply (Yojson.Safe.from_file spec) in
      let entries, ops, skipped = one spec group prefix modname outdir title in
      Printf.printf "%s: %d types, %d operations, %d skipped\n" modname (List.length entries)
        (List.length ops) (List.length skipped)
  | _ ->
      prerr_endline "usage: cfgen SPEC GROUP PREFIX MODULE OUTDIR TITLE | cfgen --all SPEC OUTDIR";
      exit 2
