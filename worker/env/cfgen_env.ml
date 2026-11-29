(* Generate env.mli / env.ml: one accessor per binding of the Worker. *)

let member k = function `Assoc l -> List.assoc_opt k l | _ -> None
let str k j = match member k j with Some (`String s) -> Some s | _ -> None

(* Escape arbitrary text for use inside an odoc code span [[...]] inside [(** ... *)]. *)
let odoc_code s =
  let b = Buffer.create (String.length s) in
  let len = String.length s in
  for i = 0 to len - 1 do
    match s.[i] with
    | '[' -> Buffer.add_string b "\\["
    | ']' -> Buffer.add_string b "\\]"
    | '\\' -> Buffer.add_string b "\\\\"
    | '(' when i + 1 < len && s.[i + 1] = '*' -> Buffer.add_string b "( "
    | '*' when i + 1 < len && s.[i + 1] = ')' -> Buffer.add_string b "* "
    | '{' when i + 1 < len && s.[i + 1] = '|' -> Buffer.add_string b "{ "
    | c -> Buffer.add_char b c
  done;
  Buffer.contents b

let module_name_of_ident fn =
  let m = String.capitalize_ascii fn in
  if m = "" || not (m.[0] >= 'A' && m.[0] <= 'Z') then "M_" ^ fn else m

(* Binding types with an OCaml implementation: TS type name ->
   (OCaml type, accessor, description). *)
let known =
  [ ("KVNamespace", ("Cloudflare_worker.Kv.t", "Cloudflare_worker.Kv.of_env", "KV namespace"));
    ("R2Bucket", ("Cloudflare_worker.R2.t", "Cloudflare_worker.R2.of_env", "R2 bucket"));
    ("D1Database", ("Cloudflare_worker.D1.t", "Cloudflare_worker.D1.of_env", "D1 database"));
    ("Queue", ("Cloudflare_worker.Queues.t", "Cloudflare_worker.Queues.of_env", "Queue (producer)"));
    ("Fetcher", ("Cloudflare_worker.Service.t", "Cloudflare_worker.Service.of_env", "Service binding"));
    (* when wrangler types can see the target Worker's entry point *)
    ("Service", ("Cloudflare_worker.Service.t", "Cloudflare_worker.Service.of_env", "Service binding"));
    ("Ai", ("Cloudflare_worker.Ai.t", "Cloudflare_worker.Ai.of_env", "Workers AI"));
    ("AnalyticsEngineDataset", ("Cloudflare_worker.Analytics_engine.t", "Cloudflare_worker.Analytics_engine.of_env", "Analytics Engine dataset"));
    ("RateLimit", ("Cloudflare_worker.Rate_limit.t", "Cloudflare_worker.Rate_limit.of_env", "Rate limiter"));
    (* The generated bindings (worker/generated) come from bindings.json,
       see [generated] below. wrangler types names every Vectorize binding VectorizeIndex (the beta
       API), not knowing the index's version; indexes created today are v2
       (Vectorize). *)
    ("VectorizeIndex", ("Cloudflare_worker_bindings.Vectorize.t", "Cloudflare_worker_bindings.Vectorize.of_env", "Vectorize index (v2)"));
    ( "DurableObjectNamespace",
      ("Cloudflare_durable_object.Namespace.t", "Cloudflare_durable_object.Namespace.of_env", "Durable Object namespace") ) ]

(* The generated bindings: each class of gen/workers/bindings.json (main
   classes and handles) and its OCaml module. *)
let generated file =
  let j = Yojson.Safe.from_file file in
  let bindings = match j with `List l -> l | j -> ( match member "bindings" j with Some (`List l) -> l | _ -> []) in
  List.concat_map
    (fun b ->
      match (str "module" b, str "class" b) with
      | Some m, Some cls ->
          let m = "Cloudflare_worker_bindings." ^ String.capitalize_ascii m in
          let title = Option.value (str "title" b) ~default:cls in
          let what = match String.index_opt title ':' with Some i -> String.sub title 0 i | None -> title in
          (cls, (m ^ ".t", m ^ ".of_env", what))
          :: (match member "handles" b with
             | Some (`Assoc l) ->
                 List.filter_map
                   (fun (k, v) -> match v with `String sub -> Some (k, (m ^ "." ^ sub ^ ".t", m ^ "." ^ sub ^ ".of_env", what ^ " (" ^ k ^ ")")) | _ -> None)
                   l
             | _ -> [])
      | _ -> [])
    bindings

(* [import("cloudflare:pipelines").Pipeline<...>] is [cloudflare:pipelines.Pipeline]. *)
let import_ref raw =
  let re = Str.regexp {|import("\([^"]*\)")\.\([A-Za-z_][A-Za-z0-9_]*\)|} in
  if Str.string_match re raw 0 then Some (Str.matched_group 1 raw ^ "." ^ Str.matched_group 2 raw) else None

(* Service<typeof import("P").X>: a service binding whose target Worker's
   entrypoint is known (X: "default" or a class name). *)
let typed_service ty =
  match (str "ref" ty, member "args" ty) with
  | Some "Service", Some (`List [ a ]) -> (
      match str "raw" a with
      | Some raw ->
          let re = Str.regexp {|typeof import("\([^"]*\)")\.\([A-Za-z_$][A-Za-z0-9_$]*\)|} in
          if Str.string_match re raw 0 then Some (Str.matched_group 1 raw, Str.matched_group 2 raw) else None
      | None -> None)
  | _ -> None

(* Handlers of an entrypoint that are not RPC methods. *)
let not_rpc = [ "fetch"; "queue"; "scheduled"; "tail"; "tailStream"; "trace"; "email"; "test"; "connect" ]

(* The module of a typed service binding: the RPC methods of the target's
   entrypoint class, generated like the runtime bindings. *)
let rpc_module ~externals ~targets ~binding (path, cls) =
  match List.assoc_opt path targets with
  | None -> None
  | Some target -> (
      let decls = match member "decls" target with Some (`List l) -> l | _ -> [] in
      let is_class d = str "kind" d = Some "class" in
      let found =
        List.find_opt
          (fun d -> is_class d && if cls = "default" then member "exportDefault" d = Some (`Bool true) else str "name" d = Some cls)
          decls
      in
      match found with
      | None -> None
      | Some d ->
          let name = Option.value (str "name" d) ~default:"Default" in
          let b =
            `Assoc
              [ ("module", `String binding); ("class", `String name); ("prefix", `String "");
                ( "title",
                  `String
                    (Printf.sprintf "The RPC methods of [%s] ([%s]), the entrypoint of the Worker bound as [%s]."
                       (odoc_code name)
                       (odoc_code (Option.value (str "source" target) ~default:path))
                       (odoc_code binding)) );
                ("generated", `String "Generated by [cfgen-env] from the target Worker's TypeScript source; do not edit.");
                ("rpc", `Bool true);
                ("exclude", `List (List.map (fun n -> `String n) not_rpc)) ]
          in
          let _, mli, ml, _ = Cfgen.Workers_emit.generate ~decls ~externals b in
          Some (name, mli, ml))

let () =
  let argv = Sys.argv in
  let n = Array.length argv in
  let known = known @ (if n >= 4 then generated argv.(3) else []) in
  let externals = if n >= 4 then fst (Cfgen.Workers_emit.config (Yojson.Safe.from_file argv.(3))) else [] in
  let targets =
    if n >= 5 then match Yojson.Safe.from_file argv.(4) with `Assoc l -> l | _ -> [] else []
  in
  match (if n >= 4 then Array.sub argv 0 3 else argv) with
  | [| _; json; outdir |] ->
      let decls = match member "decls" (Yojson.Safe.from_file json) with Some (`List l) -> l | _ -> [] in
      let env =
        List.find_opt
          (fun d ->
            List.mem (str "name" d) [ Some "__BaseEnv_Env"; Some "Cloudflare.Env"; Some "Env" ]
            && match member "members" d with Some (`List (_ :: _)) -> true | _ -> false)
          decls
      in
      let members = match Option.bind env (member "members") with Some (`List l) -> l | _ -> [] in
      let mli = Buffer.create 1024 and ml = Buffer.create 1024 in
      Buffer.add_string mli
        "(** The Worker's bindings. Generated by [cfgen-env] from the wrangler\n\
        \    configuration (through [wrangler types]); do not edit. *)\n\n\
         type t = Cloudflare_worker.env\n\n";
      Buffer.add_string ml "(* Generated by cfgen-env; do not edit. *)\n\ntype t = Cloudflare_worker.env\n\n";
      let used_fns = Hashtbl.create 16 and used_mods = Hashtbl.create 16 in
      let fresh tbl base =
        let rec go i =
          let cand = if i = 1 then base else Printf.sprintf "%s_%d" base i in
          if Hashtbl.mem tbl cand then go (i + 1)
          else (
            Hashtbl.add tbl cand ();
            cand)
        in
        go 1
      in
      List.iter
        (fun m ->
          match (str "member" m, str "name" m, member "type" m) with
          | Some "property", Some name, Some ty ->
              let fn = fresh used_fns (Cfgen.Normalise.value_name name) in
              let ty_name =
                match ty with
                | `Assoc _ -> (
                    match (str "ref" ty, str "kw" ty, member "lit" ty) with
                    | Some r, _, _ -> `Ref r
                    | _ -> (
                        match Option.bind (str "raw" ty) import_ref with
                        | Some r -> `Ref r
                        | None -> (
                            match (str "kw" ty, member "lit" ty) with
                            | Some "string", _ -> `String
                            | _, Some (`String v) -> `Lit v
                            | _ -> `Other)))
                | _ -> `Other
              in
              let rpc =
                match ty_name with
                | `Ref "Service" -> Option.bind (typed_service ty) (rpc_module ~externals ~targets ~binding:name)
                | _ -> None
              in
              (match (ty_name, rpc) with
              | `Ref "Service", Some (cls, rmli, rml) ->
                  let m = fresh used_mods (module_name_of_ident fn) in
                  Printf.bprintf mli
                    "module %s : sig\n%s\n  val service : t -> Cloudflare_worker.Service.t\n  (** The binding, e.g. for [Cloudflare_worker.Service.fetch]. *)\nend\n\nval %s : t -> %s.t\n(** Service binding [%s], to a Worker whose entrypoint is [%s]. *)\n\n"
                    m rmli fn m (odoc_code name) (odoc_code cls);
                  Printf.bprintf ml "module %s = struct\n%s\n  let service x = Cloudflare_worker.Service.of_any (to_any x)\nend\n\nlet %s env = %s.of_env env %S\n\n" m rml fn m name
              | `Ref r, _ when List.mem_assoc r known ->
                  let oty, accessor, what = List.assoc r known in
                  Printf.bprintf mli "val %s : t -> %s\n(** %s [%s]. *)\n\n" fn oty what (odoc_code name);
                  Printf.bprintf ml "let %s env = %s env %S\n\n" fn accessor name
              | (`String | `Lit _), _ ->
                  let doc =
                    match ty_name with
                    | `Lit v -> Printf.sprintf "Variable [%s] (currently [%s])." (odoc_code name) (odoc_code (Printf.sprintf "%S" v))
                    | _ -> Printf.sprintf "Variable or secret [%s]." (odoc_code name)
                  in
                  Printf.bprintf mli "val %s : t -> string\n(** %s Raises [Failure] if it is not set. *)\n\n" fn doc;
                  Printf.bprintf ml
                    "let %s env =\n  match Cloudflare_worker.var env %S with\n  | Some v -> v\n  | None -> failwith %S\n\n"
                    fn name (Printf.sprintf "binding %s is not set" name)
              | `Ref r, _ ->
                  Printf.bprintf mli "val %s : t -> Js_of_ocaml.Js.Unsafe.any\n(** Binding [%s], of type [%s]: no OCaml binding for it yet. *)\n\n" fn (odoc_code name) (odoc_code r);
                  Printf.bprintf ml "let %s env = Js_of_ocaml.Js.Unsafe.get env (Js_of_ocaml.Js.string %S)\n\n" fn name
              | `Other, _ ->
                  Printf.bprintf mli "val %s : t -> Js_of_ocaml.Js.Unsafe.any\n(** Binding [%s] (raw JS value). *)\n\n" fn (odoc_code name);
                  Printf.bprintf ml "let %s env = Js_of_ocaml.Js.Unsafe.get env (Js_of_ocaml.Js.string %S)\n\n" fn name)
          | _ -> ())
        members;
      let write f s = Out_channel.with_open_bin (Filename.concat outdir f) (fun oc -> output_string oc s) in
      write "env.mli" (Buffer.contents mli);
      write "env.ml" (Buffer.contents ml);
      Printf.printf "env: %d bindings\n" (List.length members)
  | _ ->
      prerr_endline "usage: cfgen-env ENV.json OUTDIR [BINDINGS.json [TARGETS.json]]";
      exit 2
