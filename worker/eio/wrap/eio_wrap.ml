(* eio_wrap Module.Path FILE.mli: an implementation of the module in direct
   style, on stdout (FILE.mli being its interface).
   eio_wrap --dune (FILE.mli | FILE.mli=Module.Path)...: the dune rules that
   produce them (see [dune] below).

   The output includes M, then shadows each function involving Lwt:
   - a result ['a Lwt.t] becomes ['a] (Cloudflare_worker_eio.await_lwt);
   - an argument [... -> 'a Lwt.t] (a callback, possibly optional) takes a
     direct-style function, run in a new group of fibers for each call
     (Cloudflare_worker_eio.to_lwt).
   Types are M's. Submodules are handled the same way. There is no .mli:
   the signature is inferred. *)

open Parsetree

let rec is_lwt (t : core_type) =
  match t.ptyp_desc with
  | Ptyp_constr
      ({ txt = Ldot ({ txt = Lident "Lwt"; _ }, { txt = "t"; _ }); _ }, [ _ ])
    ->
      true
  | Ptyp_poly (_, t) -> is_lwt t
  | _ -> false

(* The arguments and the result of a function type. *)
let rec arrows (t : core_type) =
  match t.ptyp_desc with
  | Ptyp_arrow (l, a, r) ->
      let args, res = arrows r in
      ((l, a) :: args, res)
  | Ptyp_poly (_, t) -> arrows t
  | _ -> ([], t)

(* A callback type: a function whose result is an Lwt promise. *)
let callback (t : core_type) =
  let args, res = arrows t in
  if args <> [] && is_lwt res then Some args else None

let involves_lwt t =
  let args, res = arrows t in
  args <> []
  && (is_lwt res || List.exists (fun (_, a) -> callback a <> None) args)

(* Parameters and arguments of a call, for [args]. *)
let param i (l : Asttypes.arg_label) =
  match l with
  | Nolabel -> (Printf.sprintf "__x%d" i, Printf.sprintf "__x%d" i)
  | Labelled s -> ("~" ^ s, s)
  | Optional s -> ("?" ^ s, s)

(* [fun ~a __c2 -> to_lwt (fun () -> cb ~a __c2)] for a callback with
   arguments [cargs]. *)
let lift_callback cb cargs =
  let ps =
    List.mapi
      (fun i (l, _) ->
        match (l : Asttypes.arg_label) with
        | Nolabel -> (Printf.sprintf "__c%d" i, Printf.sprintf "__c%d" i)
        | Labelled s ->
            (Printf.sprintf "~%s:__c%d" s i, Printf.sprintf "~%s:__c%d" s i)
        | Optional s ->
            (Printf.sprintf "?%s:__c%d" s i, Printf.sprintf "?%s:__c%d" s i))
      cargs
  in
  Printf.sprintf "(fun %s -> Cloudflare_worker_eio.to_lwt (fun () -> %s %s))"
    (String.concat " " (List.map fst ps))
    cb
    (String.concat " " (List.map snd ps))

let wrap_value buf ~path name (t : core_type) =
  let args, res = arrows t in
  let ps = List.mapi (fun i (l, _) -> param i l) args in
  let call =
    List.map2
      (fun (_, v) (l, a) ->
        match (l : Asttypes.arg_label) with
        | Nolabel -> (
            match callback a with Some c -> lift_callback v c | None -> v)
        | Labelled s -> (
            match callback a with
            | Some c -> Printf.sprintf "~%s:%s" s (lift_callback v c)
            | None -> "~" ^ s)
        | Optional s -> (
            match callback a with
            | Some c ->
                Printf.sprintf "?%s:(Option.map (fun %s -> %s) %s)" s v
                  (lift_callback v c) v
            | None -> "?" ^ s))
      ps args
  in
  let target = String.concat "." (path @ [ name ]) in
  let body = Printf.sprintf "%s %s" target (String.concat " " call) in
  Printf.bprintf buf "let %s %s = %s\n" name
    (String.concat " " (List.map fst ps))
    (if is_lwt res then
       Printf.sprintf "Cloudflare_worker_eio.await_lwt (%s)" body
     else body)

let rec signature_has_lwt (s : signature) =
  List.exists
    (fun (i : signature_item) ->
      match i.psig_desc with
      | Psig_value v -> involves_lwt v.pval_type
      | Psig_module { pmd_type = { pmty_desc = Pmty_signature s; _ }; _ } ->
          signature_has_lwt s
      | _ -> false)
    s

let rec wrap_signature buf ~path (s : signature) =
  List.iter
    (fun (i : signature_item) ->
      match i.psig_desc with
      | Psig_value v when involves_lwt v.pval_type ->
          wrap_value buf ~path v.pval_name.txt v.pval_type
      | Psig_module
          {
            pmd_name = { txt = Some m; _ };
            pmd_type = { pmty_desc = Pmty_signature s; _ };
            _;
          }
        when signature_has_lwt s ->
          Printf.bprintf buf "\nmodule %s = struct\n  include %s\n\n" m
            (String.concat "." (path @ [ m ]));
          let inner = Buffer.create 256 in
          wrap_signature inner ~path:(path @ [ m ]) s;
          String.split_on_char '\n' (Buffer.contents inner)
          |> List.iter (fun l -> if l <> "" then Printf.bprintf buf "  %s\n" l);
          Buffer.add_string buf "end\n\n"
      | _ -> ())
    s

let parse file =
  let ic = open_in_bin file in
  Fun.protect
    ~finally:(fun () -> close_in ic)
    (fun () ->
      let lexbuf = Lexing.from_channel ic in
      Location.init lexbuf file;
      Parse.interface lexbuf)

let module_name file =
  String.capitalize_ascii (Filename.remove_extension (Filename.basename file))

let wrap m file =
  let buf = Buffer.create 4096 in
  Printf.bprintf buf
    "(* Generated by eio-wrap from %s: %s in direct style, with Eio. See %s\n\
    \   for the documentation. Do not edit. *)\n\n\
     [@@@ocaml.warning \"-32\"]\n\n\
     include %s\n\n"
    (Filename.basename file) m m m;
  wrap_signature buf ~path:[ m ] (parse file);
  print_string (Buffer.contents buf)

(* The rules for the interfaces involving Lwt, sorted by file. An argument is
   FILE.mli (the module named after the file, inside [prefix] if given) or
   FILE.mli=Module.Path (e.g. a submodule of a library's main module), or
   FILE.mli=Module.Path:name, to name the target (on a clash). A
   file given both ways takes the module path (so that it can also be in the
   rule's %{deps}, to be depended on). The target is named after the
   module's last component, without a [Cloudflare_] prefix: the wrapping
   library's name says what it is (e.g. Cloudflare_worker_eio_bindings.Vectorize,
   Cloudflare_worker_eio_bindings.Html_rewriter). *)
let dune ?prefix args =
  let parsed =
    List.map
      (fun a ->
        match String.index_opt a '=' with
        | Some i ->
            ( String.sub a 0 i,
              Some (String.sub a (i + 1) (String.length a - i - 1)) )
        | None -> (a, None))
      args
  in
  let mapping file =
    List.find_map (fun (f, m) -> if f = file then m else None) parsed
  in
  let module_of file =
    match mapping file with
    | Some m -> (
        match String.index_opt m ':' with
        | Some i -> String.sub m 0 i
        | None -> m)
    | None -> (
        match prefix with
        | Some p -> p ^ "." ^ module_name file
        | None -> module_name file)
  in
  let name_of file =
    match mapping file with
    | Some m -> (
        match String.index_opt m ':' with
        | Some i -> Some (String.sub m (i + 1) (String.length m - i - 1))
        | None -> None)
    | None -> None
  in
  let target_of m =
    let last =
      match List.rev (String.split_on_char '.' m) with l :: _ -> l | [] -> m
    in
    let last = String.uncapitalize_ascii last in
    let pre = "cloudflare_" in
    let n = String.length pre in
    if String.length last > n && String.sub last 0 n = pre then
      String.sub last n (String.length last - n)
    else last
  in
  let files = List.sort_uniq compare (List.map fst parsed) in
  let entries =
    files
    |> List.filter (fun f -> signature_has_lwt (parse f))
    |> List.map (fun f ->
        let m = module_of f in
        ((match name_of f with Some n -> n | None -> target_of m), f, m))
  in
  let seen = Hashtbl.create 16 in
  List.iter
    (fun (base, f, _) ->
      if Hashtbl.mem seen base then (
        Printf.eprintf "eio_wrap: duplicate target %s.ml (for %s)\n" base f;
        exit 2);
      Hashtbl.add seen base ())
    entries;
  print_string
    "; Generated by eio-wrap --dune; do not edit (dune build @runtest, then \
     dune promote).\n";
  List.iter
    (fun (base, f, m) ->
      Printf.printf
        "\n\
         (rule\n\
        \ (target %s.ml)\n\
        \ (deps %s)\n\
        \ (action\n\
        \  (with-stdout-to %%{target}\n\
        \   (run %%{exe:../wrap/eio_wrap.exe} %s %%{deps}))))\n"
        base f m)
    entries

let () =
  match Array.to_list Sys.argv with
  | _ :: "--dune" :: "--prefix" :: prefix :: files -> dune ~prefix files
  | _ :: "--dune" :: files -> dune files
  | [ _; m; file ] -> wrap m file
  | _ ->
      prerr_endline
        "usage: eio_wrap Module.Path FILE.mli | eio_wrap --dune [--prefix \
         Module] (FILE.mli | FILE.mli=Module.Path)...";
      exit 2
