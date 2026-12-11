(* worker-bundle [--durable-object NAME | --workflow NAME]... INPUT OUTDIR

   INPUT is the output of js_of_ocaml (X.bc.js) or wasm_of_ocaml
   (X.bc.wasm.js, with the X.bc.wasm.assets/ directory next to it). OUTDIR
   receives index.js (the Worker's entry point), the loader shim, ocaml.js,
   and for wasm_of_ocaml the .wasm files and modules.js, which imports them
   as pre-compiled WebAssembly modules.

   Each --durable-object NAME exports a Durable Object class NAME, defined
   in OCaml with Cloudflare_durable_object.define, and each --workflow NAME
   a Workflow class, defined with Cloudflare_workflow.define (JS classes
   must be exported statically, hence the names here). *)

let read f = In_channel.with_open_bin f In_channel.input_all

let write dir f s =
  Out_channel.with_open_bin (Filename.concat dir f) (fun oc ->
      output_string oc s)

let usage () =
  prerr_endline
    "usage: worker-bundle [--durable-object NAME | --workflow NAME]... \
     INPUT.bc.js|INPUT.bc.wasm.js OUTDIR";
  exit 2

let reserved_names =
  [
    (* JS reserved keywords *)
    "await";
    "break";
    "case";
    "catch";
    "class";
    "const";
    "continue";
    "debugger";
    "default";
    "delete";
    "do";
    "else";
    "enum";
    "export";
    "extends";
    "false";
    "finally";
    "for";
    "function";
    "if";
    "implements";
    "import";
    "in";
    "instanceof";
    "interface";
    "let";
    "new";
    "null";
    "package";
    "private";
    "protected";
    "public";
    "return";
    "static";
    "super";
    "switch";
    "this";
    "throw";
    "true";
    "try";
    "typeof";
    "var";
    "void";
    "while";
    "with";
    "yield";
    (* Shim top-level bindings in index.js *)
    "ready";
    "handlers";
    "handler";
    "Entrypoint";
    "reserved";
    "durableObject";
    "workflow";
    "DurableObject";
    "WorkerEntrypoint";
    "WorkflowEntrypoint";
    "NonRetryableError";
    "EmailMessage";
    "connect";
  ]

let is_identifier s =
  s <> ""
  && String.for_all
       (function
         | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '$' -> true | _ -> false)
       s
  && (not (match s.[0] with '0' .. '9' -> true | _ -> false))
  && not (List.mem s reserved_names)

let js_string s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter
    (function
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | '\n' -> Buffer.add_string b "\\n"
      | '\r' -> Buffer.add_string b "\\r"
      | '\t' -> Buffer.add_string b "\\t"
      | c when Char.code c < 0x20 -> Printf.bprintf b "\\u%04x" (Char.code c)
      | c -> Buffer.add_char b c)
    s;
  Buffer.add_char b '"';
  Buffer.contents b

let rec parse classes = function
  | (("--durable-object" | "--workflow") as kind) :: name :: rest ->
      if not (is_identifier name) then (
        Printf.eprintf
          "worker-bundle: %S is not a valid exported JS class name\n" name;
        exit 2);
      if List.mem_assoc name classes then (
        Printf.eprintf "worker-bundle: duplicate class name %S\n" name;
        exit 2);
      let base = if kind = "--workflow" then "workflow" else "durableObject" in
      parse ((name, base) :: classes) rest
  | [ input; outdir ] -> (List.rev classes, input, outdir)
  | _ -> usage ()

let () =
  match parse [] (List.tl (Array.to_list Sys.argv)) with
  | classes, input, outdir ->
      if not (Sys.file_exists outdir) then Sys.mkdir outdir 0o755
      else
        (* Remove stale .wasm files when reusing an output directory. *)
        Array.iter
          (fun f ->
            if Filename.check_suffix f ".wasm" then
              Sys.remove (Filename.concat outdir f))
          (Sys.readdir outdir);
      write outdir "index.js"
        (Shim_files.index_js
        ^ String.concat ""
            (List.map
               (fun (c, base) ->
                 Printf.sprintf "export class %s extends %s(%s) {}\n" c base
                   (js_string c))
               classes));
      write outdir "prelude.js" Shim_files.prelude_js;
      write outdir "postlude.js" Shim_files.postlude_js;
      let wasm_loader = Filename.check_suffix input ".wasm.js" in
      (* js_of_ocaml: an OCaml exception escaping initialisation would be a
         raw array; see __ocaml_init_error in prelude.js. *)
      write outdir "ocaml.js"
        (if wasm_loader then read input
         else
           "try {\n" ^ read input
           ^ "\n} catch (e) {\n  throw globalThis.__ocaml_init_error(e);\n}\n");
      let assets = Filename.remove_extension input ^ ".assets" in
      let wasm =
        if wasm_loader then (
          if not (Sys.file_exists assets) then (
            Printf.eprintf "worker-bundle: missing wasm assets directory %s\n"
              assets;
            exit 1);
          let files =
            List.sort compare
              (List.filter
                 (fun f -> Filename.check_suffix f ".wasm")
                 (Array.to_list (Sys.readdir assets)))
          in
          if files = [] then (
            Printf.eprintf "worker-bundle: no .wasm files found in %s\n" assets;
            exit 1);
          files)
        else []
      in
      List.iter (fun f -> write outdir f (read (Filename.concat assets f))) wasm;
      let imports =
        List.mapi
          (fun i f ->
            Printf.sprintf "import m%d from %s;\n" i (js_string ("./" ^ f)))
          wasm
      in
      let entries =
        List.mapi
          (fun i f ->
            Printf.sprintf "  %s: m%d,\n"
              (js_string (Filename.remove_extension f))
              i)
          wasm
      in
      write outdir "modules.js"
        ("// Generated by worker-bundle: pre-compiled modules for the \
          wasm_of_ocaml loader.\n" ^ String.concat "" imports
       ^ "export default {\n" ^ String.concat "" entries ^ "};\n")
