(* TypeScript declarations, as extracted by gen/workers/extract/extract.mjs
   (types/runtime.json), to JSON Schema, for the normaliser: the data types
   of the Workers runtime APIs become OCaml types with jsont codecs, as
   those of the OpenAPI specification do.

   Values cross the JS boundary through their JSON encoding
   (Cloudflare_js.encode/decode), so only what JSON can carry is typed:
   anything else (functions, classes with methods, ArrayBuffers, …) is a
   JSON value or a raw JS value, decided by the caller. *)

type json = Yojson.Safe.t

let member k (j : json) =
  match j with `Assoc l -> List.assoc_opt k l | _ -> None

let str k j = match member k j with Some (`String s) -> Some s | _ -> None
let list k j = match member k j with Some (`List l) -> l | _ -> []
let bool k j = match member k j with Some (`Bool b) -> b | _ -> false

type ctx = {
  decls : (string, json) Hashtbl.t;
  handles : string list;  (** classes bound as abstract types: not data *)
  schemas : (string, json) Hashtbl.t;  (** the components produced *)
  mutable order : string list;
}

let make ~decls ~handles =
  let tbl = Hashtbl.create 2048 in
  List.iter
    (fun d -> Option.iter (fun n -> Hashtbl.replace tbl n d) (str "name" d))
    decls;
  { decls = tbl; handles; schemas = Hashtbl.create 64; order = [] }

(* JSDoc to Markdown: {@link X} becomes [X] in code, @property lines a
   list, other tags are dropped. *)
let clean_doc d =
  let d =
    Str.global_replace (Str.regexp "{@link +\\([^} ]+\\)[^}]*}") "`\\1`" d
  in
  let lines = String.split_on_char '\n' d in
  let lines =
    List.filter_map
      (fun l ->
        let t = String.trim l in
        if String.length t > 10 && String.sub t 0 10 = "@property " then
          let rest = String.trim (String.sub t 10 (String.length t - 10)) in
          match String.index_opt rest ' ' with
          | Some i ->
              Some
                (Printf.sprintf "- `%s`: %s" (String.sub rest 0 i)
                   (String.trim (String.sub rest i (String.length rest - i))))
          | None -> Some ("- `" ^ rest ^ "`")
        else if String.length t > 0 && t.[0] = '@' then None
        else Some l)
      lines
  in
  (* A list must start a block. *)
  let rec fix prev = function
    | [] -> []
    | l :: rest ->
        let is_item = String.length l > 1 && String.sub l 0 2 = "- " in
        let prev_item = String.length prev > 1 && String.sub prev 0 2 = "- " in
        if is_item && (not prev_item) && String.trim prev <> "" then
          "" :: l :: fix l rest
        else l :: fix l rest
  in
  String.concat "\n" (fix "" lines)

let any : json = `Assoc []
let typed t : json = `Assoc [ ("type", `String t) ]

let is_nullish t =
  match str "kw" t with
  | Some ("null" | "undefined" | "void") -> true
  | _ -> false

let with_doc doc (s : json) =
  let doc = Option.map clean_doc doc in
  match (doc, s) with
  | Some d, `Assoc l when not (List.mem_assoc "$ref" l) ->
      `Assoc (l @ [ ("description", `String d) ])
  | Some d, s -> `Assoc [ ("allOf", `List [ s ]); ("description", `String d) ]
  | None, s -> s

let nullable (s : json) =
  match s with
  | `Assoc l when not (List.mem_assoc "$ref" l) ->
      `Assoc (l @ [ ("nullable", `Bool true) ])
  | s -> `Assoc [ ("allOf", `List [ s ]); ("nullable", `Bool true) ]

(* Does a declaration describe an object with behaviour (methods), as
   opposed to plain data? *)
let has_methods d =
  List.exists
    (fun m ->
      str "member" m = Some "method" || str "member" m = Some "constructor")
    (list "members" d)
  || str "kind" d = Some "class"

let is_handle ctx name = List.mem name ctx.handles

(* Classification of a reference, for the callers. *)
let ref_kind ctx name =
  if is_handle ctx name then `Handle
  else
    match Hashtbl.find_opt ctx.decls name with
    | Some d when has_methods d -> `Raw
    | Some _ -> `Data
    | None -> `Raw

let typed_arrays =
  [
    "Float32Array";
    "Float64Array";
    "Int8Array";
    "Int16Array";
    "Int32Array";
    "Uint8Array";
    "Uint16Array";
    "Uint32Array";
    "Uint8ClampedArray";
  ]

type prop = {
  pname : string;
  optional : bool;
  pty : json;
  pdoc : string option;
}

let lits (t : json) =
  match member "union" t with
  | Some (`List l) ->
      List.filter_map
        (fun u ->
          match member "lit" u with Some (`String s) -> Some s | _ -> None)
        l
  | _ -> ( match member "lit" t with Some (`String s) -> [ s ] | _ -> [])

let args t = list "args" t

(* Substitute type parameters (generic declarations, instantiated). *)
let rec subst env (t : json) : json =
  match t with
  | `Assoc l -> (
      match (List.assoc_opt "ref" l, List.assoc_opt "args" l) with
      | Some (`String n), Some (`List []) when List.mem_assoc n env ->
          List.assoc n env
      | _ -> `Assoc (List.map (fun (k, v) -> (k, subst env v)) l))
  | `List l -> `List (List.map (subst env) l)
  | t -> t

let instantiate d targs =
  let tps = List.filter_map (str "name") (list "typeParams" d) in
  let defaults =
    List.map
      (fun tp ->
        Option.value (member "default" tp)
          ~default:(`Assoc [ ("kw", `String "unknown") ]))
      (list "typeParams" d)
  in
  let env =
    List.mapi
      (fun i n ->
        ( n,
          match List.nth_opt targs i with
          | Some a -> a
          | None -> List.nth defaults i ))
      tps
  in
  fun t -> subst env t

(* The properties of an object type, through interfaces, type literals,
   intersections and Partial / Pick / Omit. *)
let rec props ctx (t : json) : prop list option =
  match (str "ref" t, args t) with
  | Some "Partial", [ a ] ->
      Option.map (List.map (fun p -> { p with optional = true })) (props ctx a)
  | Some "Required", [ a ] ->
      Option.map (List.map (fun p -> { p with optional = false })) (props ctx a)
  | Some "Readonly", [ a ] -> props ctx a
  | Some "Pick", [ a; k ] ->
      Option.map
        (List.filter (fun p -> List.mem p.pname (lits k)))
        (props ctx a)
  | Some "Omit", [ a; k ] ->
      Option.map
        (List.filter (fun p -> not (List.mem p.pname (lits k))))
        (props ctx a)
  | Some n, targs -> (
      match Hashtbl.find_opt ctx.decls n with
      | Some d
        when str "kind" d = Some "interface" || str "kind" d = Some "class" ->
          let inst = instantiate d targs in
          let own = members_props (List.map inst (list "members" d)) in
          let inherited =
            List.filter_map (fun e -> props ctx (inst e)) (list "extends" d)
          in
          Some (List.concat inherited @ own)
      | Some d when str "kind" d = Some "type" ->
          Option.bind (member "type" d) (fun ty ->
              props ctx (instantiate d targs ty))
      | _ -> None)
  | None, _ -> (
      match (member "object" t, member "inter" t, member "union" t) with
      | Some (`List ms), _, _ -> Some (members_props ms)
      | _, Some (`List l), _ ->
          (* a property in several parts: one property, required if any
             part requires it *)
          let ps = List.map (props ctx) l in
          if List.for_all Option.is_some ps then
            Some
              (List.fold_left
                 (fun acc p ->
                   match List.find_opt (fun q -> q.pname = p.pname) acc with
                   | Some q ->
                       List.map (fun r -> if r.pname = p.pname then { q with optional = q.optional && p.optional } else r) acc
                   | None -> acc @ [ p ])
                 [] (List.concat_map Option.get ps))
          else None
      | _, _, Some (`List l) when List.for_all (fun u -> not (is_nullish u)) l ->
          (* a union of object types (e.g. "at least one of to, cc, bcc"):
             all their properties, required if required in each *)
          let ps = List.map (props ctx) l in
          if ps <> [] && List.for_all Option.is_some ps then
            let all = List.map Option.get ps in
            Some
              (List.fold_left
                 (fun acc p ->
                   if List.exists (fun q -> q.pname = p.pname) acc then acc
                   else
                     let required_everywhere =
                       List.for_all (fun alt -> List.exists (fun q -> q.pname = p.pname && not q.optional) alt) all
                     in
                     acc @ [ { p with optional = not required_everywhere } ])
                 [] (List.concat all))
          else None
      | _ -> None)

and members_props ms =
  List.filter_map
    (fun m ->
      match (str "member" m, str "name" m, member "type" m) with
      | Some "property", Some pname, Some pty when not (bool "static" m) ->
          Some { pname; optional = bool "optional" m; pty; pdoc = str "doc" m }
      | _ -> None)
    ms

let index_signature (t : json) =
  match member "object" t with
  | Some (`List ms) ->
      List.find_map
        (fun m ->
          if str "member" m = Some "index" then member "type" m else None)
        ms
  | _ -> None

let rec schema ctx (t : json) : json =
  match t with
  | `Assoc _ -> (
      match str "kw" t with
      | Some "string" -> typed "string"
      | Some ("number" | "bigint") -> typed "number"
      | Some "boolean" -> typed "boolean"
      | Some _ -> any
      | None -> (
          match member "lit" t with
          | Some (`String s) ->
              `Assoc
                [ ("type", `String "string"); ("enum", `List [ `String s ]) ]
          | Some (`Int _ | `Float _) -> typed "number"
          | Some (`Bool _) -> typed "boolean"
          | Some _ -> any
          | None -> (
              match member "array" t with
              | Some a ->
                  `Assoc [ ("type", `String "array"); ("items", schema ctx a) ]
              | None -> (
                  match member "union" t with
                  | Some (`List l) -> union ctx l
                  | _ -> (
                      match str "ref" t with
                      | Some n -> reference ctx n (args t) t
                      | None -> object_schema ctx t)))))
  | _ -> any

and union ctx l =
  let nonnull = List.filter (fun u -> not (is_nullish u)) l in
  let has_null = List.length nonnull < List.length l in
  let s =
    match nonnull with
    | [] -> any
    | _
      when List.for_all
             (fun u ->
               match member "lit" u with Some (`String _) -> true | _ -> false)
             nonnull ->
        `Assoc
          [
            ("type", `String "string");
            ( "enum",
              `List (List.map (fun u -> Option.get (member "lit" u)) nonnull) );
          ]
    | _ -> (
        (* nested unions are flattened *)
        let alts =
          List.concat_map
            (fun u ->
              match schema ctx u with
              | `Assoc [ ("oneOf", `List l) ] -> l
              | s -> [ s ])
            nonnull
        in
        let alts = List.sort_uniq compare alts in
        if List.mem any alts then any
        else
          match alts with
          | [ s ] -> s
          | alts -> `Assoc [ ("oneOf", `List alts) ])
  in
  if has_null && s <> any then nullable s else s

and reference ctx n targs t =
  match (n, targs) with
  | ("Array" | "ReadonlyArray"), [ a ] ->
      `Assoc [ ("type", `String "array"); ("items", schema ctx a) ]
  | ("ArrayBuffer" | "ArrayBufferView" | "Uint8Array"), _ ->
      (* bytes, as arrays of numbers through JSON (see Cloudflare_js) *)
      `Assoc [ ("type", `String "array"); ("items", typed "number"); ("x-bytes", `Bool true) ]
  | _ when List.mem n typed_arrays ->
      `Assoc [ ("type", `String "array"); ("items", typed "number") ]
  | "Record", [ _; v ] ->
      `Assoc
        [ ("type", `String "object"); ("additionalProperties", schema ctx v) ]
  | "Exclude", [ u; x ] ->
      let alts t =
        match member "union" (resolve ctx t) with
        | Some (`List l) -> l
        | _ -> [ resolve ctx t ]
      in
      let removed = List.map (schema ctx) (alts x) in
      union ctx
        (List.filter (fun a -> not (List.mem (schema ctx a) removed)) (alts u))
  | ("Partial" | "Pick" | "Omit" | "Required" | "Readonly"), _ ->
      object_schema ctx t
  | _ -> (
      match ref_kind ctx n with
      | `Handle | `Raw -> any
      | `Data -> (
          let d = Hashtbl.find ctx.decls n in
          if list "typeParams" d <> [] then
            (* generic: instantiated in place *)
            match str "kind" d with
            | Some "type" ->
                schema ctx (instantiate d targs (Option.get (member "type" d)))
            | _ -> object_schema ctx t
          else
            (* aliases of arrays, scalars or maps are inlined, so that
               unions of them collapse *)
            let inline =
              match (str "kind" d, member "type" d) with
              | Some "type", Some ty -> (
                  match schema ctx ty with
                  | `Assoc l as s
                    when not
                           (List.exists
                              (fun k -> List.mem_assoc k l)
                              [ "properties"; "oneOf"; "allOf"; "$ref" ]
                           || List.length (list "enum" s) > 1) ->
                      Some s
                  | _ -> None)
              | _ -> None
            in
            match inline with
            | Some s -> s
            | None ->
                component ctx n d;
                `Assoc [ ("$ref", `String ("#/components/schemas/" ^ n)) ]))

(* Follow type aliases, for Exclude. *)
and resolve ctx t =
  match str "ref" t with
  | Some n -> (
      match Hashtbl.find_opt ctx.decls n with
      | Some d when str "kind" d = Some "type" && list "typeParams" d = [] ->
          resolve ctx (Option.get (member "type" d))
      | _ -> t)
  | None -> t

and object_schema ctx t =
  match props ctx t with
  | Some ps ->
      let properties =
        List.map (fun p -> (p.pname, with_doc p.pdoc (schema ctx p.pty))) ps
      in
      let required =
        List.filter_map
          (fun p -> if p.optional then None else Some (`String p.pname))
          ps
      in
      let extra =
        match index_signature t with
        | Some v -> [ ("additionalProperties", schema ctx v) ]
        | None -> []
      in
      if ps = [] && extra <> [] then
        `Assoc ([ ("type", `String "object") ] @ extra)
      else
        `Assoc
          ([ ("type", `String "object"); ("properties", `Assoc properties) ]
          @ (if required = [] then [] else [ ("required", `List required) ])
          @ extra)
  | None -> any

and component ctx n d =
  if not (Hashtbl.mem ctx.schemas n) then (
    Hashtbl.replace ctx.schemas n any;
    let s =
      match str "kind" d with
      | Some "type" -> schema ctx (Option.get (member "type" d))
      | _ ->
          object_schema ctx (`Assoc [ ("ref", `String n); ("args", `List []) ])
    in
    Hashtbl.replace ctx.schemas n (with_doc (str "doc" d) s);
    ctx.order <- n :: ctx.order)

(* A spec holding the components, for Normalise. *)
let spec ctx : json =
  `Assoc
    [
      ( "components",
        `Assoc
          [
            ( "schemas",
              `Assoc
                (List.rev_map
                   (fun n -> (n, Hashtbl.find ctx.schemas n))
                   ctx.order) );
          ] );
    ]
