(* Bindings to Workers runtime APIs, from their TypeScript declarations:
   the code generator of cloudflare-gen-workers (gen/src/workers_gen.ml) and cloudflare-gen-env.

   cloudflare-gen-workers RUNTIME.json BINDINGS.json OUTDIR

   Bindings to Workers runtime APIs, generated from their TypeScript
   declarations (gen/workers/types/runtime.json, from extract.mjs). BINDINGS.json
   lists the modules to generate:

     [{"module": "vectorize", "class": "Vectorize", "prefix": "Vectorize",
       "title": "...", "handles": {"OtherClass": "Submodule"}}, ...]

   [class] becomes the module's abstract type [t]; [handles] are other
   classes, bound as submodules (e.g. the instances a Workflow returns). Data
   types go through Ts_schema and Normalise, and become OCaml types with
   jsont codecs, as in the REST API; values cross the JS boundary through
   their JSON encoding (Cloudflare_js). Methods that cannot be translated
   (overloads, rest parameters, callbacks) are listed in the module's doc. *)

module N = Normalise
module T = Ts_schema

(* The generated code calls Cloudflare_runtime (codecs, unions); byte
   arrays (x-bytes) are Cloudflare_js's. *)
let env =
  Emit.env ~bytes_codec:"Cloudflare_js.bytes_jsont"
    ~runtime:Cloudflare_profile.t.runtime ()

let member = T.member
let str = T.str
let list = T.list

type kind =
  | Data of N.ty * bool  (** type, nullable *)
  | Handle of string * bool
      (** OCaml module path ("" for the module itself), nullable *)
  | Handle_list of string * bool  (** list of handles, nullable *)
  | Raw of bool  (** raw JS value, nullable *)
  | Unit

type cls = { tsname : string; path : string  (** "" for the main class *) }

(* Unwrap T | null | undefined. *)
let strip_null t =
  match member "union" t with
  | Some (`List l) -> (
      let rest = List.filter (fun u -> not (T.is_nullish u)) l in
      let nullable = List.length rest < List.length l in
      match rest with
      | [ u ] -> (u, nullable)
      | [] -> (`Assoc [ ("kw", `String "void") ], false)
      | _ -> (`Assoc [ ("union", `List rest) ], nullable))
  | _ -> (t, false)

let schema_builtins =
  [
    "Array";
    "ReadonlyArray";
    "Record";
    "Exclude";
    "Partial";
    "Pick";
    "Omit";
    "Required";
    "Readonly";
  ]
  @ T.typed_arrays

(* First pass: what kind of value a TS type is; for data, its schema (the
   normaliser's type comes in the second pass, once all components are
   known). *)
type pre =
  | PData of Yojson.Safe.t * bool
  | PHandle of string * bool
  | PHandle_list of string * bool
  | PRaw of bool
  | PUnit

let handle_path classes n =
  Option.map (fun c -> c.path) (List.find_opt (fun c -> c.tsname = n) classes)

let array_elem t =
  match member "array" t with
  | Some a -> Some a
  | None -> (
      match (str "ref" t, list "args" t) with
      | Some ("Array" | "ReadonlyArray"), [ a ] -> Some a
      | _ -> None)

(* True when a union contains a Handle, Raw runtime class, or function —
   values that cannot cross the JS boundary via JSON.stringify/parse. *)
let rec has_non_data ctx classes t =
  let t, _ = strip_null t in
  match (str "ref" t, member "union" t, member "fn" t) with
  | _, _, Some _ -> true
  | Some n, _, _ when handle_path classes n <> None -> true
  | Some n, _, _
    when (not (List.mem n schema_builtins)) && T.ref_kind ctx n = `Raw ->
      true
  | _, Some (`List l), _ -> List.exists (has_non_data ctx classes) l
  | _ -> false

let classify ctx classes t =
  let t, nullable = strip_null t in
  match (str "kw" t, str "ref" t, array_elem t) with
  | Some ("void" | "undefined"), _, _ -> PUnit
  | _, Some n, _ when handle_path classes n <> None ->
      PHandle (Option.get (handle_path classes n), nullable)
  | _, _, Some elem -> (
      let elem, elem_null = strip_null elem in
      match str "ref" elem with
      | Some n when (not elem_null) && handle_path classes n <> None ->
          PHandle_list (Option.get (handle_path classes n), nullable)
      | _ -> PData (T.schema ctx t, nullable))
  | _, Some n, _
    when (not (List.mem n schema_builtins)) && T.ref_kind ctx n = `Raw ->
      PRaw nullable
  | _ ->
      if member "fn" t <> None || has_non_data ctx classes t then PRaw nullable
      else PData (T.schema ctx t, nullable)

(* JSDoc to odoc: the description (Markdown), then @param / @return. *)
let rec doc_of jsdoc =
  match jsdoc with
  | None -> None
  | Some d ->
      let lines = String.split_on_char '\n' d in
      let is_tag l = String.length l > 0 && l.[0] = '@' in
      (* Partition into description lines (before/outside @tags) and @tag blocks. *)
      let desc_lines = ref [] in
      let tag_blocks = ref [] in
      let cur_tag = ref None in
      let flush_tag () =
        match !cur_tag with
        | None -> ()
        | Some (name, body) ->
            tag_blocks :=
              (name, String.trim (String.concat " " (List.rev body)))
              :: !tag_blocks;
            cur_tag := None
      in
      List.iter
        (fun l ->
          let t = String.trim l in
          if is_tag t then (
            flush_tag ();
            match String.index_opt t ' ' with
            | Some i ->
                let name = String.sub t 1 (i - 1)
                and rest = String.trim (String.sub t i (String.length t - i)) in
                cur_tag := Some (name, [ rest ])
            | None -> cur_tag := Some (String.sub t 1 (String.length t - 1), []))
          else
            match !cur_tag with
            | Some (name, body) ->
                if t = "" then flush_tag ()
                else cur_tag := Some (name, t :: body)
            | None -> desc_lines := l :: !desc_lines)
        lines;
      flush_tag ();
      let text = String.concat "\n" (List.rev !desc_lines) in
      let tags =
        List.filter_map
          (fun (name, rest) ->
            match name with
            | "param" -> (
                match String.index_opt rest ' ' with
                | Some j ->
                    Some
                      (Printf.sprintf "@param %s %s"
                         (N.value_name (String.sub rest 0 j))
                         (clean_tag
                            (String.trim
                               (String.sub rest j (String.length rest - j)))))
                | None -> None)
            | ("returns" | "return") when rest <> "" ->
                Some ("@return " ^ clean_tag rest)
            | _ -> None)
          (List.rev !tag_blocks)
      in
      let text =
        Option.value (Markdown_odoc.convert (T.clean_doc text)) ~default:""
      in
      Some
        (String.concat "\n\n"
           (List.filter (( <> ) "") [ text; String.concat "\n" tags ]))

(* Tag text, through the same cleaning as descriptions ({@link X}, which
   odoc would read as a code block, and Markdown). *)
and clean_tag r =
  match Markdown_odoc.convert (T.clean_doc r) with
  | Some s -> String.concat " " (String.split_on_char '\n' s)
  | None -> r

let item_doc ~indent = function
  | None -> ("", "")
  | Some d when Markdown_odoc.comment_safe d ->
      ( Printf.sprintf "%s(** %s *)\n" indent
          (String.concat ("\n" ^ indent ^ "    ") (String.split_on_char '\n' d)),
        "" )
  | Some d -> ("", Printf.sprintf "%s[@@ocaml.doc %S]\n" indent d)

type param = {
  name : string;
  optional : bool;
  kind : pre;
  const : string option;
      (** a single string literal: passed as is, not a parameter *)
}

type meth = {
  ts : string;
  fn : string;
  params : param list;
  ret : pre;
  async : bool;
  mdoc : string option;
}

type property = {
  pts : string;
  pfn : string;
  pkind : pre;
  pdoc : string option;
  pnullable : bool;
  pasync : bool;  (** a promise: an Lwt getter *)
}

(* A class's members, and those it inherits (extends), own ones first. *)
let rec all_members ctx d =
  let own = list "members" d in
  let names = List.filter_map (str "name") own in
  let inherited =
    List.concat_map
      (fun e ->
        match Option.bind (str "ref" e) (Hashtbl.find_opt ctx.T.decls) with
        | Some p ->
            List.filter
              (fun m ->
                match str "name" m with
                | Some n -> not (List.mem n names)
                | None -> false)
              (all_members ctx p)
        | None -> [])
      (list "extends" d)
  in
  own @ inherited

let members ?(overloads = []) ctx classes d =
  let ms = all_members ctx d in
  let names =
    List.filter_map
      (fun m -> if str "member" m = Some "method" then str "name" m else None)
      ms
  in
  let count n = List.length (List.filter (( = ) n) names) in
  let used = ref [ "t"; "of_env"; "to_any"; "of_any" ] in
  let fresh base =
    let n = N.uniq !used base in
    used := n :: !used;
    n
  in
  let skipped = ref [] in
  (* Overloads: "overloads": {"Class.method": [name or null, ...]} in
     BINDINGS.json gives an OCaml name to each signature, in order. *)
  let seen = Hashtbl.create 8 in
  let methods =
    List.filter_map
      (fun m ->
        match (str "member" m, str "name" m, member "sig" m) with
        | Some "method", Some ts, Some s when not (T.bool "static" m) ->
            let ps = list "params" s in
            let index = Option.value (Hashtbl.find_opt seen ts) ~default:0 in
            Hashtbl.replace seen ts (index + 1);
            let overload_name =
              match List.assoc_opt ts overloads with
              | Some (`List names) -> (
                  match List.nth_opt names index with
                  | Some (`String n) -> Some (Some n)
                  | _ -> Some None)
              | _ -> None
            in
            if count ts > 1 && overload_name = None then (
              if not (List.mem_assoc ts !skipped) then
                skipped := (ts, "overloaded") :: !skipped;
              None)
            else if overload_name = Some None then None
            else if List.exists (fun p -> T.bool "rest" p) ps then (
              skipped := (ts, "rest parameter") :: !skipped;
              None)
            else
              let ret_ty =
                Option.value (member "returns" s)
                  ~default:(`Assoc [ ("kw", `String "void") ])
              in
              let async, ret_ty =
                match (str "ref" ret_ty, list "args" ret_ty) with
                | Some "Promise", [ a ] -> (true, a)
                | _ -> (false, ret_ty)
              in
              let used_params = ref [ "t" ] in
              let params =
                List.map
                  (fun p ->
                    let pty =
                      Option.value (member "type" p)
                        ~default:(`Assoc [ ("kw", `String "unknown") ])
                    in
                    let _, nullable = strip_null pty in
                    let base =
                      N.value_name (Option.value (str "name" p) ~default:"arg")
                    in
                    let pname = N.uniq !used_params base in
                    used_params := pname :: !used_params;
                    {
                      name = pname;
                      optional = T.bool "optional" p || nullable;
                      kind = classify ctx classes pty;
                      const =
                        (match member "lit" pty with
                        | Some (`String l) when not (T.bool "optional" p) ->
                            Some l
                        | _ -> None);
                    })
                  ps
              in
              if
                List.exists
                  (fun p ->
                    match member "type" p with
                    | Some t -> member "fn" (fst (strip_null t)) <> None
                    | None -> false)
                  ps
              then (
                skipped := (ts, "callback parameter") :: !skipped;
                None)
              else
                Some
                  {
                    ts;
                    fn =
                      fresh
                        (match overload_name with
                        | Some (Some n) -> n
                        | _ -> N.value_name ts);
                    params;
                    ret = classify ctx classes ret_ty;
                    async;
                    mdoc = doc_of (str "doc" s);
                  }
        | _ -> None)
      ms
  in
  let properties =
    List.filter_map
      (fun m ->
        match (str "member" m, str "name" m, member "type" m) with
        | Some "property", Some pts, Some ty when not (T.bool "static" m) ->
            let pasync, ty =
              match (str "ref" ty, list "args" ty) with
              | Some "Promise", [ a ] -> (true, a)
              | _ -> (false, ty)
            in
            let _, pnullable = strip_null ty in
            Some
              {
                pts;
                pfn = fresh (N.value_name pts);
                pkind = classify ctx classes ty;
                pdoc = doc_of (str "doc" m);
                pnullable = pnullable || T.bool "optional" m;
                pasync;
              }
        | _ -> None)
      ms
  in
  (methods, properties, List.rev !skipped)

(* Second pass: the normaliser's types. *)
let resolve st ~hint = function
  | PData (s, nullable) -> Data (N.ty_of st ~hint s, nullable)
  | PHandle (p, nullable) -> Handle (p, nullable)
  | PHandle_list (p, nullable) -> Handle_list (p, nullable)
  | PRaw nullable -> Raw nullable
  | PUnit -> Unit

let handle_ty path = if path = "" then "t" else path ^ ".t"

let ty_s ~nullable = function
  | Data (ty, n) ->
      if n || nullable then Emit.ty_atom env ty ^ " option"
      else Emit.ty_s env ty
  | Handle (p, n) ->
      if n || nullable then handle_ty p ^ " option" else handle_ty p
  | Handle_list (p, n) ->
      let base = handle_ty p ^ " list" in
      if n || nullable then "(" ^ base ^ ") option" else base
  | Raw n ->
      if n || nullable then "Js_of_ocaml.Js.Unsafe.any option"
      else "Js_of_ocaml.Js.Unsafe.any"
  | Unit -> "unit"

let ty_s_param = function
  | Data (ty, _) -> Emit.ty_s env ty
  | Handle (p, _) -> handle_ty p
  | Handle_list (p, _) -> handle_ty p ^ " list"
  | Raw _ -> "Js_of_ocaml.Js.Unsafe.any"
  | Unit -> "unit"

let encode name = function
  | Data (ty, _) ->
      Printf.sprintf "Cloudflare_js.encode %s %s" (Emit.codec env ty) name
  | Handle (p, _) ->
      Printf.sprintf "%s %s" (if p = "" then "to_any" else p ^ ".to_any") name
  | Handle_list (p, _) ->
      let fn = if p = "" then "to_any" else p ^ ".to_any" in
      Printf.sprintf "Cloudflare_js.array (Stdlib.List.map %s %s)" fn name
  | Raw _ -> name
  | Unit -> "Js_of_ocaml.Js.Unsafe.inject Js_of_ocaml.Js.undefined"

let decode ~what ~nullable k v =
  let one =
    match k with
    | Data (ty, _) ->
        Printf.sprintf "Cloudflare_js.decode ~what:%S %s" what
          (Emit.codec env ty)
    | Handle (p, _) -> if p = "" then "of_any" else p ^ ".of_any"
    | Handle_list (p, _) ->
        let fn = if p = "" then "of_any" else p ^ ".of_any" in
        Printf.sprintf "(fun a -> Stdlib.List.map %s (Cloudflare_js.list a))" fn
    | Raw _ -> "Stdlib.Fun.id"
    | Unit -> "ignore"
  in
  let is_opt =
    nullable
    ||
    match k with
    | Data (_, n) | Handle (_, n) | Handle_list (_, n) | Raw n -> n
    | Unit -> false
  in
  match k with
  | Unit -> Printf.sprintf "ignore %s" v
  | _ when is_opt -> Printf.sprintf "Cloudflare_js.opt (%s) %s" one v
  | _ -> Printf.sprintf "(%s) %s" one v

let emit_class st ~cls ~indent mli ml (methods, properties) =
  let ind = indent in
  Printf.bprintf mli
    "%stype t\n\n\
     %sval to_any : t -> Js_of_ocaml.Js.Unsafe.any\n\
     %sval of_any : Js_of_ocaml.Js.Unsafe.any -> t\n\n"
    ind ind ind;
  Printf.bprintf ml
    "%stype t = Js_of_ocaml.Js.Unsafe.any\n\n\
     %slet to_any x = x\n\
     %slet of_any x = x\n\n"
    ind ind ind;
  List.iter
    (fun p ->
      let k = resolve st ~hint:(N.module_name (cls ^ "_" ^ p.pts)) p.pkind in
      let before, after = item_doc ~indent:ind p.pdoc in
      Buffer.add_string mli before;
      Printf.bprintf mli "%sval %s : t -> %s%s\n%s\n" ind p.pfn
        (ty_s ~nullable:p.pnullable k)
        (if p.pasync then " Lwt.t" else "")
        after;
      let what = cls ^ "." ^ p.pts in
      if p.pasync then
        Printf.bprintf ml
          "%slet %s t =\n\
           %s  Lwt.map (fun r -> %s)\n\
           %s    (Cloudflare_js.await ~what:%S (Cloudflare_js.sync ~what:%S \
           (fun () -> Js_of_ocaml.Js.Unsafe.get t %S)))\n\n"
          ind p.pfn ind
          (decode ~what ~nullable:p.pnullable k "r")
          ind what what p.pts
      else
        Printf.bprintf ml "%slet %s t = %s\n\n" ind p.pfn
          (decode ~what ~nullable:p.pnullable k
             (Printf.sprintf
                "(Cloudflare_js.sync ~what:%S (fun () -> \
                 Js_of_ocaml.Js.Unsafe.get t %S))"
                what p.pts)))
    properties;
  List.iter
    (fun m ->
      let params =
        List.map
          (fun p ->
            (p, resolve st ~hint:(N.module_name (m.ts ^ "_" ^ p.name)) p.kind))
          m.params
      in
      let ret = resolve st ~hint:(N.module_name (m.ts ^ "_result")) m.ret in
      let opt, req =
        List.partition
          (fun (p, _) -> p.optional)
          (List.filter (fun (p, _) -> p.const = None) params)
      in
      let sig_ =
        List.map
          (fun (p, k) -> Printf.sprintf "?%s:%s -> " p.name (ty_s_param k))
          opt
        @ [ "t -> " ]
        @ List.map (fun (_, k) -> ty_s_param k ^ " -> ") req
      in
      let before, after = item_doc ~indent:ind m.mdoc in
      Buffer.add_string mli before;
      Printf.bprintf mli "%sval %s : %s%s%s\n%s\n" ind m.fn
        (String.concat "" sig_) (ty_s ~nullable:false ret)
        (if m.async then " Lwt.t" else "")
        after;
      let args =
        List.map
          (fun (p, k) ->
            match p.const with
            | Some l -> Printf.sprintf "Some (Cloudflare_js.js_str %S)" l
            | None ->
                if p.optional then
                  Printf.sprintf "Stdlib.Option.map (fun x -> %s) %s"
                    (encode "x" k) p.name
                else Printf.sprintf "Some (%s)" (encode p.name k))
          params
      in
      let what = cls ^ "." ^ m.ts in
      let call =
        Printf.sprintf "%S (Cloudflare_js.args [ %s ])" m.ts
          (String.concat "; " args)
      in
      Printf.bprintf ml "%slet %s %st %s =\n" ind m.fn
        (String.concat "" (List.map (fun (p, _) -> "?" ^ p.name ^ " ") opt))
        (String.concat " " (List.map (fun (p, _) -> p.name) req));
      if m.async then
        Printf.bprintf ml
          "%s  Lwt.map (fun r -> %s)\n\
           %s    (Cloudflare_js.call ~what:%S t %s)\n\n"
          ind
          (decode ~what ~nullable:false ret "r")
          ind what call
      else
        Printf.bprintf ml "%s  %s\n\n" ind
          (decode ~what ~nullable:false ret
             (Printf.sprintf
                "(Cloudflare_js.sync ~what:%S (fun () -> \
                 Cloudflare_js.meth_call t %s))"
                what call)))
    methods

(* Corrections to the declarations, found against the live APIs:
   "overrides": {"Decl.member": TYPE} in BINDINGS.json, TYPE in the
   extractor's format (e.g. {"kw": "string"}); for a method,
   {"returns": TYPE} replaces its result type. *)
let apply_overrides decls overrides =
  List.fold_left
    (fun decls (key, ty) ->
      match String.index_opt key '.' with
      | None -> failwith ("override " ^ key ^ ": expected Decl.member")
      | Some i ->
          let dname = String.sub key 0 i
          and mname = String.sub key (i + 1) (String.length key - i - 1) in
          let found = ref false in
          let patch_member m =
            match (member "returns" ty, member "sig" m) with
            | Some ret, Some (`Assoc sig_) when str "name" m = Some mname -> (
                found := true;
                let sig_ =
                  `Assoc
                    (List.map
                       (fun (k, v) ->
                         if k = "returns" then (k, ret) else (k, v))
                       sig_)
                in
                match m with
                | `Assoc l ->
                    `Assoc
                      (List.map
                         (fun (k, v) -> if k = "sig" then (k, sig_) else (k, v))
                         l)
                | m -> m)
            | _ ->
                if str "name" m = Some mname && member "type" m <> None then (
                  found := true;
                  match m with
                  | `Assoc l ->
                      `Assoc
                        (List.map
                           (fun (k, v) ->
                             if k = "type" then (k, ty) else (k, v))
                           l)
                  | m -> m)
                else m
          in
          let rec patch_type t =
            match t with
            | `Assoc l ->
                `Assoc
                  (List.map
                     (fun (k, v) ->
                       if k = "object" then
                         ( k,
                           `List
                             (List.map patch_member
                                (match v with `List l -> l | _ -> [])) )
                       else (k, patch_type v))
                     l)
            | `List l -> `List (List.map patch_type l)
            | t -> t
          in
          let decls =
            List.map
              (fun d ->
                if str "name" d <> Some dname then d
                else
                  match d with
                  | `Assoc l ->
                      `Assoc
                        (List.map
                           (fun (k, v) ->
                             match (k, v) with
                             | "members", `List ms ->
                                 (k, `List (List.map patch_member ms))
                             | "type", t -> (k, patch_type t)
                             | _ -> (k, v))
                           l)
                  | d -> d)
              decls
          in
          if not !found then failwith ("override " ^ key ^ ": no such member");
          decls)
    decls overrides

(* Configuration (BINDINGS.json): a list of bindings, or {"externals": {TS
   type: OCaml module}, "bindings": [...]}, where an external module (with
   [t], [to_any], [of_any]) stands for a TS type bound elsewhere (e.g.
   Fetcher: Cloudflare_worker.Service). *)
let config j =
  match j with
  | `List l -> ([], l)
  | c ->
      ( (match member "externals" c with
        | Some (`Assoc l) ->
            List.map
              (fun (k, v) ->
                { tsname = k; path = Yojson.Safe.Util.to_string v })
              l
        | _ -> []),
        list "bindings" c )

(* One binding: its module name, interface, implementation, and a report
   line. *)
let generate ~decls ~externals b =
  let modname = Option.get (str "module" b)
  and main = Option.get (str "class" b) in
  let prefix = Option.value (str "prefix" b) ~default:main in
  let handles =
    match member "handles" b with
    | Some (`Assoc l) ->
        List.map (fun (k, v) -> (k, Yojson.Safe.Util.to_string v)) l
    | _ -> []
  in
  let classes =
    { tsname = main; path = "" }
    :: List.map (fun (k, v) -> { tsname = k; path = v }) handles
  in
  let decls =
    apply_overrides decls
      (match member "overrides" b with Some (`Assoc l) -> l | _ -> [])
  in
  let ctx =
    T.make ~decls ~handles:(List.map (fun c -> c.tsname) (classes @ externals))
  in
  let decl n = Hashtbl.find ctx.T.decls n in
  (* First pass: schemas. *)
  let per_class =
    List.map
      (fun c ->
        ( c,
          members
            ~overloads:
              (List.filter_map
                 (fun (k, v) ->
                   match String.index_opt k '.' with
                   | Some i when String.sub k 0 i = c.tsname ->
                       Some (String.sub k (i + 1) (String.length k - i - 1), v)
                   | _ -> None)
                 (match member "overloads" b with
                 | Some (`Assoc l) -> l
                 | _ -> []))
            ctx (classes @ externals) (decl c.tsname) ))
      classes
  in
  (* "exclude": method names left out (e.g. a Worker's fetch handler) *)
  let exclude =
    List.filter_map
      (function `String n -> Some n | _ -> None)
      (list "exclude" b)
  in
  (* "rpc": calls through an RPC stub, which always return promises *)
  let rpc = T.bool "rpc" b in
  let per_class =
    List.map
      (fun (c, (ms, ps, sk)) ->
        ( c,
          ( List.filter_map
              (fun (m : meth) ->
                if List.mem m.ts exclude then None
                else Some (if rpc then { m with async = true } else m))
              ms,
            ps,
            sk ) ))
      per_class
  in
  let st =
    N.make_state ~profile:Cloudflare_profile.t ~spec:(T.spec ctx) ~prefix ()
  in
  let mli = Buffer.create 16384 and ml = Buffer.create 16384 in
  let body_mli = Buffer.create 16384 and body_ml = Buffer.create 16384 in
  (* Submodules in dependency order, then the main class. In a
     class, a reference to itself is [t]; a reference to the main
     class (from a submodule) or to a submodule not defined yet
     (a cycle) is a raw JS value. *)
  let handle_paths =
    List.filter_map (fun c -> if c.path = "" then None else Some c.path) classes
  in
  let kinds (methods, properties, _) =
    List.concat_map
      (fun (m : meth) -> m.ret :: List.map (fun (p : param) -> p.kind) m.params)
      methods
    @ List.map (fun p -> p.pkind) properties
  in
  let deps (c, ms) =
    List.sort_uniq compare
      (List.filter_map
         (function
           | (PHandle (p, _) | PHandle_list (p, _))
             when p <> c.path && List.mem p handle_paths ->
               Some p
           | _ -> None)
         (kinds ms))
  in
  let rec topo emitted = function
    | [] -> List.rev emitted
    | remaining ->
        let ready, _ =
          List.partition
            (fun x ->
              List.for_all
                (fun d -> List.exists (fun (c, _) -> c.path = d) emitted)
                (deps x))
            remaining
        in
        let next = match ready with x :: _ -> x | [] -> List.hd remaining in
        topo (next :: emitted) (List.filter (fun x -> x != next) remaining)
  in
  let handles_sorted =
    topo [] (List.filter (fun (c, _) -> c.path <> "") per_class)
  in
  let normalise before (c, (methods, properties, sk)) =
    let fix = function
      | PHandle (p, n) when p = c.path -> PHandle ("", n)
      | PHandle ("", n) when c.path <> "" -> PRaw n
      | PHandle (p, n) when List.mem p handle_paths && not (List.mem p before)
        ->
          PRaw n
      | PHandle_list (p, n) when p = c.path -> PHandle_list ("", n)
      | PHandle_list ("", n) when c.path <> "" -> PRaw n
      | PHandle_list (p, n)
        when List.mem p handle_paths && not (List.mem p before) ->
          PRaw n
      | k -> k
    in
    ( c,
      ( List.map
          (fun (m : meth) ->
            {
              m with
              ret = fix m.ret;
              params =
                List.map
                  (fun (p : param) -> { p with kind = fix p.kind })
                  m.params;
            })
          methods,
        List.map (fun p -> { p with pkind = fix p.pkind }) properties,
        sk ) )
  in
  let ordered =
    let before = ref [] in
    List.map
      (fun x ->
        let r = normalise !before x in
        before := (fst x).path :: !before;
        r)
      (handles_sorted @ List.filter (fun (c, _) -> c.path = "") per_class)
  in
  List.iter
    (fun (c, (methods, properties, _)) ->
      if c.path = "" then (
        Printf.bprintf body_mli "(** {1 [%s]} *)\n\n" c.tsname;
        emit_class st ~cls:c.tsname ~indent:"" body_mli body_ml
          (methods, properties);
        Buffer.add_string body_mli
          "val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t\n\
           (** [of_env env name]: the binding [name] of the Worker's \
           environment. *)\n";
        Buffer.add_string body_ml
          "let of_env env name = Js_of_ocaml.Js.Unsafe.get env \
           (Js_of_ocaml.Js.string name)\n")
      else
        let before, after =
          item_doc ~indent:"" (Some (Printf.sprintf "[%s]." c.tsname))
        in
        Buffer.add_string body_mli before;
        Printf.bprintf body_mli "module %s : sig\n" c.path;
        Printf.bprintf body_ml "module %s = struct\n" c.path;
        emit_class st ~cls:c.tsname ~indent:"  " body_mli body_ml
          (methods, properties);
        (* for bindings whose type is this class (e.g. one AI Search
           instance) *)
        Buffer.add_string body_mli
          "  val of_env : Js_of_ocaml.Js.Unsafe.any -> string -> t\n";
        Buffer.add_string body_ml
          "  let of_env env name = Js_of_ocaml.Js.Unsafe.get env \
           (Js_of_ocaml.Js.string name)\n";
        Printf.bprintf body_mli "end%s\n\n" after;
        Buffer.add_string body_ml "end\n\n")
    ordered;
  let entries = N.entries st in
  List.iter
    (fun (c : cls) ->
      if
        c.path <> ""
        && List.exists (fun (e : N.entry) -> e.mname = c.path) entries
      then
        failwith
          (Printf.sprintf
             "%s: submodule %s (for %s) has the name of a type: choose another \
              in \"handles\""
             modname c.path c.tsname))
    classes;
  let skipped =
    List.concat_map
      (fun (c, (_, _, sk)) ->
        List.map (fun (n, r) -> (c.tsname ^ "." ^ n, r)) sk)
      per_class
  in
  (* A plain comment, which odoc leaves out of the documentation. *)
  Buffer.add_string mli
    "(* Generated by cloudflare-gen-workers; do not edit. *)\n\n";
  Printf.bprintf mli "(** %s%s *)\n\n"
    (String.trim (Option.value (str "title" b) ~default:main))
    (match skipped with
    | [] -> ""
    | l ->
        "\n\n    Not generated:\n    {ul\n"
        ^ String.concat ""
            (List.map
               (fun (n, r) ->
                 Printf.sprintf "     {- %s: %s.}\n"
                   (Markdown_odoc.code_span n)
                   r)
               l)
        ^ "    }");
  Buffer.add_string ml
    "(* Generated by cloudflare-gen-workers; do not edit. *)\n\n\
     [@@@warning \"-30-32\"]\n\n";
  if entries <> [] then Buffer.add_string mli "(** {1 Types} *)\n\n";
  Emit.emit_entries env ~fallback:(fun _ -> None) mli ml entries;
  Buffer.add_buffer mli body_mli;
  Buffer.add_buffer ml body_ml;
  let report =
    Printf.sprintf "%s: %d types, %d methods and properties, %d not generated"
      modname (List.length entries)
      (List.fold_left
         (fun acc (_, (m, p, _)) -> acc + List.length m + List.length p)
         0 per_class)
      (List.length skipped)
  in
  (modname, Buffer.contents mli, Buffer.contents ml, report)
