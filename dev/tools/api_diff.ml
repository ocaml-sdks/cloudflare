(* api_diff OLD NEW: what changed between two generated api/ trees, in the
   interfaces: areas and groups (files) added or removed, and, per file,
   operations ([val]) and types (top-level modules) removed or added. A
   module removed and another added in the same file is usually a rename.
   Files whose interface changed otherwise (members, docs) are counted, and
   listed with -v, which also gives the names. *)

let read_lines f = In_channel.with_open_bin f In_channel.input_all |> String.split_on_char '\n'

(* Top-level items of an .mli: "module X", "module rec X", "and X", "val f". *)
let items f =
  List.fold_left
    (fun (mods, vals) l ->
      let word prefix =
        if String.starts_with ~prefix l then
          let rest = String.sub l (String.length prefix) (String.length l - String.length prefix) in
          let n = try String.index_from rest 0 ' ' with Not_found -> String.length rest in
          Some (String.sub rest 0 n)
        else None
      in
      match (word "module rec ", word "module ", word "and ", word "val ") with
      | Some m, _, _, _ | None, Some m, _, _ | None, None, Some m, _ -> (m :: mods, vals)
      | None, None, None, Some v -> (mods, v :: vals)
      | _ -> (mods, vals))
    ([], []) (read_lines f)

let mlis dir =
  Sys.readdir dir |> Array.to_list
  |> List.concat_map (fun area ->
         let d = Filename.concat dir area in
         if Sys.is_directory d then
           Sys.readdir d |> Array.to_list
           |> List.filter (fun f -> Filename.check_suffix f ".mli")
           |> List.map (fun f -> Filename.concat area f)
         else [])
  |> List.sort compare

let diff a b = List.filter (fun x -> not (List.mem x b)) a

let () =
  let verbose, old_dir, new_dir =
    match Sys.argv with
    | [| _; "-v"; o; n |] -> (true, o, n)
    | [| _; o; n |] -> (false, o, n)
    | _ -> prerr_endline "usage: api_diff [-v] OLD_API_DIR NEW_API_DIR"; exit 2
  in
  let old_files = mlis old_dir and new_files = mlis new_dir in
  let removed_files = diff old_files new_files and added_files = diff new_files old_files in
  let count what l = if l <> [] then Printf.printf "%s: %d\n" what (List.length l) in
  count "files removed" removed_files;
  if verbose then List.iter (Printf.printf "  - %s\n") removed_files;
  count "files added" added_files;
  if verbose then List.iter (Printf.printf "  + %s\n") added_files;
  let totals = Array.make 4 0 and changed = ref 0 and other = ref [] in
  List.iter
    (fun f ->
      if List.mem f new_files then (
        let om, ov = items (Filename.concat old_dir f) and nm, nv = items (Filename.concat new_dir f) in
        let l = [ diff ov nv; diff nv ov; diff om nm; diff nm om ] in
        if (not (List.exists (( <> ) []) l))
           && read_lines (Filename.concat old_dir f) <> read_lines (Filename.concat new_dir f)
        then other := f :: !other;
        if List.exists (( <> ) []) l then (
          incr changed;
          Printf.printf "%s:%s\n" f
            (String.concat ""
               (List.map2
                  (fun what x -> if x = [] then "" else Printf.sprintf " %s %d" what (List.length x))
                  [ "-val"; "+val"; "-module"; "+module" ] l));
          List.iteri (fun i x -> totals.(i) <- totals.(i) + List.length x) l;
          if verbose then
            List.iter2
              (fun sign x -> List.iter (Printf.printf "    %s %s\n" sign) (List.rev x))
              [ "-val"; "+val"; "-module"; "+module" ] l)))
    old_files;
  if verbose && !other <> [] then (
    print_endline "members or docs changed:";
    List.iter (Printf.printf "  %s\n") (List.rev !other));
  Printf.printf
    "files: %d removed, %d added, %d with operations or types changed, %d with members or docs changed (of %d); \
     operations: %d removed, %d added; types: %d removed, %d added\n"
    (List.length removed_files) (List.length added_files) !changed (List.length !other) (List.length old_files)
    totals.(0) totals.(1) totals.(2) totals.(3)
