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

(* --tree: one library per area (first segment of the group name), with a
   main module nesting the groups: dns.analytics.reports ->
   Cloudflare_api_dns.Analytics.Reports. *)
let tree spec outdir =
  let open Cfgen.Normalise in
  let groups = Hashtbl.create 1024 in
  (match member "paths" spec with
  | Some (`Assoc paths) ->
      List.iter
        (fun (_, item) ->
          List.iter
            (fun m ->
              match Option.bind (member m item) (str "x-fern-sdk-group-name") with
              | Some g -> Hashtbl.replace groups g ()
              | None -> ())
            methods)
        paths
  | _ -> ());
  let groups = List.sort compare (Hashtbl.fold (fun g () acc -> g :: acc) groups []) in
  let by_area = Hashtbl.create 256 in
  List.iter
    (fun g ->
      let area, rest = match String.split_on_char '.' g with a :: r -> (a, r) | [] -> assert false in
      Hashtbl.replace by_area area ((g, rest) :: Option.value ~default:[] (Hashtbl.find_opt by_area area)))
    groups;
  let areas = List.sort compare (Hashtbl.fold (fun a _ acc -> a :: acc) by_area []) in
  let total_ops = ref 0 and total_skipped = ref 0 in
  List.iter
    (fun area ->
      let lib = "cloudflare_api_" ^ value_name area in
      let dir = Filename.concat outdir (value_name area) in
      if not (Sys.file_exists dir) then Sys.mkdir dir 0o755;
      let members = List.rev (Hashtbl.find by_area area) in
      (* flat module per group *)
      let used = ref [ lib ] in
      let flat =
        List.map
          (fun (g, rest) ->
            let base = match rest with [] -> "api" | r -> value_name (String.concat "_" r) in
            let m = uniq !used base in
            used := m :: !used;
            let entries, ops, skipped = one spec g "" m dir g in
            total_ops := !total_ops + List.length ops;
            total_skipped := !total_skipped + List.length skipped;
            (g, rest, String.capitalize_ascii m, List.map (fun (e : entry) -> e.mname) entries))
          members
      in
      (* main module: a tree of submodules *)
      let b = Buffer.create 4096 in
      Printf.bprintf b
        "(** Cloudflare API: [%s].\n\n\
        \    Bindings generated by [cfgen] from Cloudflare's OpenAPI specification. Each\n\
        \    submodule corresponds to a group of operations of the API. *)\n\n"
        area;
      let rec node indent prefix =
        let here = List.find_opt (fun (_, rest, _, _) -> rest = prefix) flat in
        let children =
          List.sort_uniq compare
            (List.filter_map
               (fun (_, rest, _, _) ->
                 let n = List.length prefix in
                 if List.length rest > n && List.filteri (fun i _ -> i < n) rest = prefix then Some (List.nth rest n) else None)
               flat)
        in
        let taken = match here with Some (_, _, _, entries) -> entries | None -> [] in
        (match here with Some (_, _, m, _) -> Printf.bprintf b "%sinclude %s\n\n" indent m | None -> ());
        List.iter
          (fun c ->
            let name = String.capitalize_ascii (value_name c) in
            let name = if List.mem name taken then name ^ "_api" else name in
            let path = prefix @ [ c ] in
            let has_children = List.exists (fun (_, rest, _, _) -> List.length rest > List.length path && List.filteri (fun i _ -> i < List.length path) rest = path) flat in
            match List.find_opt (fun (_, rest, _, _) -> rest = path) flat with
            | Some (g, _, m, _) when not has_children ->
                Printf.bprintf b "%s(** Group [%s]. *)\n%smodule %s = %s\n\n" indent g indent name m
            | _ ->
                Printf.bprintf b "%smodule %s = struct\n" indent name;
                node (indent ^ "  ") path;
                Printf.bprintf b "%send\n\n" indent)
          children
      in
      node "" [];
      write dir (lib ^ ".ml") (Buffer.contents b);
      write dir "dune"
        (Printf.sprintf
           "; Generated by cfgen (gen-api.sh); do not edit.\n\
            (library\n (name %s)\n (public_name cloudflare-api.%s)\n (libraries cloudflare_runtime jsont)\n (flags (:standard -w -a)))\n"
           lib area))
    areas;
  Printf.printf "%d areas, %d groups, %d operations (%d skipped)\n" (List.length areas) (List.length groups) !total_ops !total_skipped

let () =
  match Array.to_list Sys.argv with
  | [ _; "--tree"; spec; outdir ] -> tree (Cfgen.Overrides.apply (Yojson.Safe.from_file spec)) outdir
  | [ _; "--all"; spec; outdir ] -> all (Cfgen.Overrides.apply (Yojson.Safe.from_file spec)) outdir
  | [ _; spec; group; prefix; modname; outdir; title ] ->
      let spec = Cfgen.Overrides.apply (Yojson.Safe.from_file spec) in
      let entries, ops, skipped = one spec group prefix modname outdir title in
      Printf.printf "%s: %d types, %d operations, %d skipped\n" modname (List.length entries)
        (List.length ops) (List.length skipped)
  | _ ->
      prerr_endline "usage: cfgen SPEC GROUP PREFIX MODULE OUTDIR TITLE | cfgen --all SPEC OUTDIR";
      exit 2
