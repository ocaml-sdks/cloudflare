(* Generated bindings (worker/generated, from the runtime declarations).
   GET / prints one line per check:
   - Hyperdrive and Secrets Store through their (local) bindings;
   - Vectorize and Workflows against JS mocks shaped as documented (they
     need real resources), which checks argument encoding and result
     decoding, including Float32Array vectors. *)
open Lwt.Syntax
module W = Cloudflare_worker
module V = Vectorize_binding
module Wf = Workflow_binding

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt
let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)
let show_json j = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)

let vectorize_mock : Js_of_ocaml.Js.Unsafe.any =
  Js_of_ocaml.Js.Unsafe.js_expr
    {|({
  describe: async () => ({ vectorCount: 3, dimensions: 4, processedUpToDatetime: 1795000000000, processedUpToMutation: 7 }),
  query: async (vector, options) => ({ count: 1, matches: [
    { id: "doc-1", score: 0.75, values: new Float32Array(vector), namespace: options.namespace,
      metadata: { lang: "ocaml", stars: 5, tags: ["fp", "ml"], typed: true } } ],
    received: options }),
  queryById: async (id, options) => ({ count: 0, matches: [] }),
  insert: async (vectors) => ({ mutationId: "insert:" + JSON.stringify(vectors) }),
  upsert: async (vectors) => ({ mutationId: "upsert:" + vectors.length }),
  deleteByIds: async (ids) => ({ mutationId: "delete:" + ids.join(",") }),
  getByIds: async (ids) => ids.map((id) => ({ id, values: new Float64Array([1, 2.5]) })),
})|}

let workflow_mock : Js_of_ocaml.Js.Unsafe.any =
  Js_of_ocaml.Js.Unsafe.js_expr
    {|(() => {
  const events = [];
  const instance = (id, params) => ({
    id,
    pause: async () => {},
    resume: async () => { throw new Error("instance " + id + " is not paused"); },
    terminate: async () => {},
    restart: async () => {},
    status: async () => ({ status: "running", output: { params, events } }),
    sendEvent: async (e) => { events.push(e); },
  });
  return {
    create: async (o) => instance(o?.id ?? "generated-id", o?.params),
    get: async (id) => instance(id),
    deleteBatch: async (ids) => ({ deleted: ids.map((id) => ({ id })), errors: [] }),
  };
})()|}

let check env =
  let buf = Buffer.create 1024 in
  let h = Env.hyperdrive env in
  line buf "hyperdrive: %s@%s:%.0f/%s (password %d chars), connection string %s" (Hyperdrive_binding.user h)
    (Hyperdrive_binding.host h) (Hyperdrive_binding.port h) (Hyperdrive_binding.database h)
    (String.length (Hyperdrive_binding.password h))
    (if String.starts_with ~prefix:"postgres" (Hyperdrive_binding.connection_string h) then "postgres://…" else "?");
  let* secret =
    Lwt.catch
      (fun () -> Lwt.map (Printf.sprintf "%S") (Secrets_store_binding.get (Env.api_key env)))
      (function Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("error: " ^ m) | e -> Lwt.fail e)
  in
  line buf "secrets store: %s" secret;
  (* Vectorize, mocked *)
  let v = V.of_any vectorize_mock in
  let* info = V.describe v in
  line buf "vectorize describe: %.0f vectors of %.0f dimensions" info.vector_count info.dimensions;
  let options : V.Query_options.t =
    { top_k = Some 3.; namespace = Some "docs"; return_values = Some true;
      return_metadata = Some (Metadata_retrieval_level All); filter = None }
  in
  let* m = V.query ~options v [ 0.5; 0.25; -1. ] in
  (match m.matches with
  | [ x ] ->
      line buf "vectorize query: %d match, id %s, score %.2f, namespace %s, values [%s], metadata %s" (int_of_float m.count) x.id x.score
        (Option.value x.namespace ~default:"-")
        (match x.values with Some l -> String.concat "; " (List.map string_of_float l) | None -> "-")
        (match x.metadata with
        | Some md -> String.concat ", " (List.map (fun (k, j) -> k ^ "=" ^ show_json j) (Cloudflare_runtime.String_map.bindings md))
        | None -> "-")
  | l -> line buf "vectorize query: %d matches" (List.length l));
  let* ins =
    V.insert v
      [ { id = "doc-2"; values = [ 1.; 2. ]; namespace = None;
          metadata = Some (Cloudflare_runtime.String_map.singleton "lang" (json {|"ocaml"|})) } ]
  in
  line buf "vectorize insert, as the mock received it: %s" ins.mutation_id;
  let* got = V.get_by_ids v [ "a"; "b" ] in
  line buf "vectorize get_by_ids (Float64Array values): %s"
    (String.concat ", " (List.map (fun (x : V.Vector.t) -> x.id ^ ":[" ^ String.concat ";" (List.map string_of_float x.values) ^ "]") got));
  (* Workflows, mocked *)
  let wf = Wf.of_any workflow_mock in
  let* i = Wf.create ~options:{ id = Some "order-42"; params = Some (json {|{"item":"book"}|}); retention = None; location_hint = None } wf in
  let* () = Wf.Instance.send_event i { type_ = "approved"; payload = json {|{"by":"bob"}|} } in
  let* s = Wf.Instance.status i in
  line buf "workflow: instance %s, status %s, output %s" (Wf.Instance.id i)
    (Wf.Instance_status_status.to_string s.status)
    (match s.output with Some o -> show_json o | None -> "-");
  let* r =
    Lwt.catch
      (fun () -> Lwt.map (fun () -> "resumed") (Wf.Instance.resume i))
      (function Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("error: " ^ m) | e -> Lwt.fail e)
  in
  line buf "workflow resume: %s" r;
  let* d = Wf.delete_batch wf [ "a"; "b" ] in
  line buf "workflow delete_batch: %d deleted, %d errors" (List.length d.deleted) (List.length d.errors);
  Lwt.return (Buffer.contents buf)

let () = W.run ~fetch:(fun _req env _ctx -> Lwt.map W.Response.text (check env)) ()
