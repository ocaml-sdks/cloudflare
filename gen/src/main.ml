(* cloudflare-gen SPEC GROUP PREFIX MODULE OUTDIR TITLE
   cloudflare-gen --all SPEC OUTDIR      (every x-fern-sdk-group-name; prints a report) *)

let write outdir f s = Out_channel.with_open_bin (Filename.concat outdir f) (fun oc -> output_string oc s)

let one spec group prefix modname outdir title =
  let ((entries, ops, skipped) as ir) = Cloudflare_gen.Normalise.run ~spec ~group ~prefix () in
  let mli, ml = Cloudflare_gen.Emit.generate ~title ~group ir in
  write outdir (modname ^ ".mli") mli;
  write outdir (modname ^ ".ml") ml;
  (entries, ops, skipped)

let all spec outdir =
  let open Cloudflare_gen.Normalise in
  let groups = Hashtbl.create 1024 and ungrouped = ref 0 in
  (match member "paths" spec with
  | Some (`Assoc paths) ->
      List.iter
        (fun (path, item) ->
          List.iter
            (fun m ->
              match member m item with
              | Some o -> (
                  match Cloudflare_gen.Profile.cloudflare.group ~path o with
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
  let open Cloudflare_gen.Normalise in
  let groups = Hashtbl.create 1024 in
  (match member "paths" spec with
  | Some (`Assoc paths) ->
      List.iter
        (fun (path, item) ->
          List.iter
            (fun m ->
              match Option.bind (member m item) (Cloudflare_gen.Profile.cloudflare.group ~path) with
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
      (* One module per group; the root group (if any) is the main module
         itself. Groups end with aliases to their subgroups, so that the
         main module needs no [include] (which odoc expands through dune's
         hidden alias module, with paths like [Lib__.Api.t]). *)
      let used = ref [ lib ] in
      let flat =
        List.map
          (fun (g, rest) ->
            let m =
              match rest with
              | [] -> lib
              | r ->
                  let m = uniq !used (value_name (String.concat "_" r)) in
                  used := m :: !used;
                  m
            in
            let entries, ops, skipped = one spec g "" m dir g in
            total_ops := !total_ops + List.length ops;
            total_skipped := !total_skipped + List.length skipped;
            (g, rest, m, List.map (fun (e : entry) -> e.mname) entries))
          members
      in
      let group_at path = List.find_opt (fun (_, rest, _, _) -> rest = path) flat in
      let is_prefix p l = List.length l > List.length p && List.filteri (fun i _ -> i < List.length p) l = p in
      (* The aliases for the children of [prefix], as a structure or a
         signature. A child with a group module lists its own children. *)
      let rec aliases ~sig_ indent prefix =
        let children =
          List.sort_uniq compare
            (List.filter_map
               (fun (_, rest, _, _) -> if is_prefix prefix rest then Some (List.nth rest (List.length prefix)) else None)
               flat)
        in
        let taken = ref (match group_at prefix with Some (_, _, _, entries) -> entries | None -> []) in
        String.concat ""
          (List.map
             (fun c ->
               let base = String.capitalize_ascii (value_name c) in
               let base = if List.mem base !taken then base ^ "_api" else base in
               let name = uniq !taken base in
               taken := name :: !taken;
               let path = prefix @ [ c ] in
               match group_at path with
               | Some (g, _, m, _) ->
                   Printf.sprintf "%smodule %s = %s
%s(** Group [%s]. *)

" indent name (String.capitalize_ascii m)
                     indent g
               | None ->
                   Printf.sprintf "%smodule %s %s
%s%send

" indent name
                     (if sig_ then ": sig" else "= struct")
                     (aliases ~sig_ (indent ^ "  ") path)
                     indent)
             children)
      in
      let append f s =
        if s <> "" then (
          let path = Filename.concat dir f in
          let old = In_channel.with_open_bin path In_channel.input_all in
          write dir f (old ^ "\n(** {1 Subgroups} *)\n\n" ^ s))
      in
      List.iter
        (fun (_, rest, m, _) ->
          append (m ^ ".ml") (aliases ~sig_:false "" rest);
          append (m ^ ".mli") (aliases ~sig_:true "" rest))
        flat;
      (* Without a root group, the main module only holds the subgroups. *)
      if group_at [] = None then
        write dir (lib ^ ".ml")
          (Printf.sprintf
             "(** Cloudflare API: [%s].\n\n\
             \    Bindings generated by [cloudflare-gen] from Cloudflare's OpenAPI specification. Each\n\
             \    submodule corresponds to a group of operations of the API. *)\n\n%s"
             area (aliases ~sig_:false "" []));
      write dir "dune"
        (Printf.sprintf
           "; Generated by cloudflare-gen (gen/gen-api.sh); do not edit.\n\
            (library\n (name %s)\n (public_name cloudflare-api.%s)\n (libraries cloudflare_runtime jsont)\n (flags (:standard -w -a)))\n"
           lib area))
    areas;
  Printf.printf "%d areas, %d groups, %d operations (%d skipped)\n" (List.length areas) (List.length groups) !total_ops !total_skipped

(* Groups for the operations of the spec that have none (their first tag,
   mapped by groups.json, or $CLOUDFLARE_GEN_GROUPS), and method names derived from
   the HTTP method and the path below the group's common base, in the
   style of Cloudflare's SDKs: GET /rulesets -> list, GET /rulesets/{id} ->
   get, POST /access/apps/{id}/revoke_tokens -> revoke_tokens. A name that
   is already taken in the group gets the scope as a suffix (_account,
   _zone): existing functions keep their names. *)
let assign_groups (spec : Yojson.Safe.t) : Yojson.Safe.t =
  let open Cloudflare_gen.Normalise in
  let env_file = Sys.getenv_opt "CLOUDFLARE_GEN_GROUPS" in
  let file = Option.value ~default:"gen/groups.json" env_file in
  if not (Sys.file_exists file) then
    if Option.is_some env_file then failwith ("groups file not found: " ^ file) else spec
  else
    let table =
      match member "groups" (Yojson.Safe.from_file file) with
      | Some (`Assoc l) -> List.filter_map (fun (k, v) -> match v with `String g -> Some (k, g) | _ -> None) l
      | _ -> []
    in
    let paths = match member "paths" spec with Some (`Assoc l) -> l | _ -> [] in
    let ops =
      List.concat_map
        (fun (path, item) -> List.filter_map (fun m -> Option.map (fun o -> (path, m, o)) (member m item)) methods)
        paths
    in
    let existing = Hashtbl.create 256 in
    List.iter
      (fun (_, _, o) ->
        match (str "x-fern-sdk-group-name" o, str "x-fern-sdk-method-name" o) with
        | Some g, Some n -> Hashtbl.add existing g (value_name n)
        | _ -> ())
      ops;
    let is_param s = String.length s > 0 && s.[0] = '{' in
    (* path segments below the scope (/accounts/{id}, /zones/{id}) *)
    let segments path =
      match List.filter (( <> ) "") (String.split_on_char '/' path) with
      | ("accounts" | "zones") :: _ :: rest -> rest
      | l -> l
    in
    let scope path =
      match List.filter (( <> ) "") (String.split_on_char '/' path) with
      | "accounts" :: _ -> "account"
      | "zones" :: _ -> "zone"
      | _ -> "other"
    in
    let tag o = match member "tags" o with Some (`List (`String t :: _)) -> Some t | _ -> None in
    let fresh =
      List.filter_map
        (fun (path, m, o) ->
          if str "x-fern-sdk-group-name" o <> None then None
          else Option.map (fun g -> (path, m, g)) (Option.bind (tag o) (fun t -> List.assoc_opt t table)))
        ops
    in
    (* common base of the new operations of a group *)
    let base_len g =
      let segs = List.filter_map (fun (p, _, g') -> if g = g' then Some (List.map (fun s -> if is_param s then "{}" else s) (segments p)) else None) fresh in
      let common = function
        | [] -> []
        | first :: rest ->
            let rec go i = function
              | x :: xs when List.for_all (fun l -> List.length l > i && List.nth l i = x) rest -> x :: go (i + 1) xs
              | _ -> []
            in
            go 0 first
      in
      List.length (common segs)
    in
    let assigned = Hashtbl.create 256 in
    let taken g n = List.mem n (Hashtbl.find_all existing g) || List.mem n (Hashtbl.find_all assigned g) in
    let names =
      List.map
        (fun (path, m, g) ->
          let segs = segments path in
          let rest = List.filteri (fun i _ -> i >= base_len g) segs in
          let statics = List.map value_name (List.filter (fun s -> not (is_param s)) rest) in
          let st = String.concat "_" statics in
          let ends_param = match List.rev segs with s :: _ -> is_param s | [] -> false in
          let plural = match List.rev statics with s :: _ -> String.length s > 1 && s.[String.length s - 1] = 's' | [] -> false in
          let verb =
            match m with
            | "get" -> if ends_param || not plural then "get" else "list"
            | "post" -> if statics = [] || plural then "create" else ""
            | "put" -> "update"
            | "patch" -> "edit"
            | _ -> "delete"
          in
          let base =
            match (verb, st) with
            | "", s -> s
            | v, "" -> v
            | v, s -> v ^ "_" ^ s
          in
          let base = if base = "" then m else base in
          let name = if taken g base then base ^ "_" ^ scope path else base in
          let name = Cloudflare_gen.Normalise.uniq (Hashtbl.find_all existing g @ Hashtbl.find_all assigned g) name in
          Hashtbl.add assigned g name;
          ((path, m), (g, name)))
        fresh
    in
    let paths =
      List.map
        (fun (path, item) ->
          match item with
          | `Assoc ms ->
              ( path,
                `Assoc
                  (List.map
                     (fun (m, o) ->
                       match (List.assoc_opt (path, m) names, o) with
                       | Some (g, n), `Assoc fields ->
                           (m, `Assoc (fields @ [ ("x-fern-sdk-group-name", `String g); ("x-fern-sdk-method-name", `String n) ]))
                       | _ -> (m, o))
                     ms) )
          | j -> (path, j))
        paths
    in
    match spec with
    | `Assoc l -> `Assoc (List.map (fun (k, v) -> if k = "paths" then (k, `Assoc paths) else (k, v)) l)
    | j -> j

(* A profile by name (default, anthropic). *)
let plain_profile name =
  match Cloudflare_gen.Profile.of_name name with
  | Some p -> p
  | None ->
      prerr_endline ("unknown profile: " ^ name);
      exit 2

(* --plain PROFILE SPEC OUTDIR LIBRARY: a plain OpenAPI specification (no envelope,
   groups from tags or paths, names from operationIds), one module per
   group in one library, calling Openapi_runtime. *)
let plain ~(profile : Cloudflare_gen.Profile.t) spec outdir lib =
  let open Cloudflare_gen.Normalise in
  let groups = Hashtbl.create 64 in
  (match member "paths" spec with
  | Some (`Assoc paths) ->
      List.iter
        (fun (path, item) ->
          List.iter
            (fun m -> match Option.bind (member m item) (profile.group ~path) with Some g -> Hashtbl.replace groups g () | None -> ())
            methods)
        paths
  | _ -> ());
  let groups = List.sort compare (Hashtbl.fold (fun g () acc -> g :: acc) groups []) in
  let used = ref [] and total_ops = ref 0 and total_skipped = ref 0 in
  let modules =
    List.map
      (fun group ->
        (* A module named like the library would be its interface, hiding
           the others. *)
        let modname = String.lowercase_ascii (uniq (String.capitalize_ascii lib :: !used) (module_name group)) in
        used := String.capitalize_ascii modname :: !used;
        let ((_, ops, skipped) as ir) = run ~profile ~spec ~group ~prefix:"" () in
        let mli, ml = Cloudflare_gen.Emit.generate ~profile ~title:group ~group ir in
        write outdir (modname ^ ".mli") mli;
        write outdir (modname ^ ".ml") ml;
        total_ops := !total_ops + List.length ops;
        total_skipped := !total_skipped + List.length skipped;
        List.iter (fun s -> Printf.printf "  skipped %s.%s (%s %s): %s\n" modname s.sk_fn s.sk_meth s.sk_path s.reason) skipped;
        modname)
      groups
  in
  write outdir "dune"
    (Printf.sprintf "(library\n (name %s)\n (modules %s)\n (libraries %s jsont)\n (flags (:standard -w -a)))\n" lib
       (String.concat " " modules) profile.runtime_library);
  Printf.printf "%d groups, %d operations (%d skipped)\n" (List.length groups) !total_ops !total_skipped

let () =
  match Array.to_list Sys.argv with
  | [ _; "--plain-group"; profile; spec; group; modname; outdir ] ->
      (* One group of a plain specification (see --plain). *)
      let profile = plain_profile profile in
      let spec = Yojson.Safe.from_file spec in
      let spec = if Cloudflare_gen.Overrides.file_from_env = None then spec else Cloudflare_gen.Overrides.apply spec in
      let spec = Cloudflare_gen.Openapi31.apply spec in
      let ir = Cloudflare_gen.Normalise.run ~profile ~spec ~group ~prefix:"" () in
      let mli, ml = Cloudflare_gen.Emit.generate ~profile ~title:group ~group ir in
      write outdir (modname ^ ".mli") mli;
      write outdir (modname ^ ".ml") ml
  | [ _; "--plain"; profile; spec; outdir; lib ] ->
      let profile = plain_profile profile in
      (* Overrides only when given ($CLOUDFLARE_GEN_OVERRIDES): the default
         file is Cloudflare's. *)
      let spec = Yojson.Safe.from_file spec in
      let spec = if Cloudflare_gen.Overrides.file_from_env = None then spec else Cloudflare_gen.Overrides.apply spec in
      plain ~profile (Cloudflare_gen.Openapi31.apply spec) outdir lib
  | [ _; "--tree"; spec; outdir ] -> tree (assign_groups (Cloudflare_gen.Overrides.apply (Yojson.Safe.from_file spec))) outdir
  | [ _; "--all"; spec; outdir ] -> all (Cloudflare_gen.Overrides.apply (Yojson.Safe.from_file spec)) outdir
  | [ _; spec; group; prefix; modname; outdir; title ] ->
      let spec = Cloudflare_gen.Overrides.apply (Yojson.Safe.from_file spec) in
      let entries, ops, skipped = one spec group prefix modname outdir title in
      Printf.printf "%s: %d types, %d operations, %d skipped\n" modname (List.length entries)
        (List.length ops) (List.length skipped)
  | _ ->
      prerr_endline "usage: cloudflare-gen SPEC GROUP PREFIX MODULE OUTDIR TITLE | cloudflare-gen --all SPEC OUTDIR";
      exit 2
