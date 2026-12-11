(* Generated bindings (worker/generated, from the runtime declarations).
   GET / prints one line per check:
   - Hyperdrive and Secrets Store through their (local) bindings;
   - Vectorize and Workflows against JS mocks shaped as documented (they
     need real resources), which checks argument encoding and result
     decoding, including Float32Array vectors. *)
open Lwt.Syntax
module W = Cloudflare_worker
module V = Cloudflare_worker_bindings.Vectorize
module Wf = Cloudflare_worker_bindings.Workflow

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt
let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)
let show_json j = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)

let vectorize_mock : Js_of_ocaml.Js.Unsafe.any =
  Js_of_ocaml.Js.Unsafe.js_expr
    {|({
  describe: async () => ({ vectorCount: 3, dimensions: 4, processedUpToDatetime: "2026-11-28T10:00:00.000Z", processedUpToMutation: "3e1464b7-9dcb-4b34-85a2-1357c24eddea" }),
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
  line buf "hyperdrive: %s@%s:%.0f/%s (password %d chars), connection string %s"
    (Cloudflare_worker_bindings.Hyperdrive.user h)
    (Cloudflare_worker_bindings.Hyperdrive.host h)
    (Cloudflare_worker_bindings.Hyperdrive.port h)
    (Cloudflare_worker_bindings.Hyperdrive.database h)
    (String.length (Cloudflare_worker_bindings.Hyperdrive.password h))
    (if
       String.starts_with ~prefix:"postgres"
         (Cloudflare_worker_bindings.Hyperdrive.connection_string h)
     then "postgres://…"
     else "?");
  let* secret =
    Lwt.catch
      (fun () ->
        Lwt.map (Printf.sprintf "%S")
          (Cloudflare_worker_bindings.Secrets_store.get (Env.api_key env)))
      (function
        | Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("error: " ^ m)
        | e -> Lwt.fail e)
  in
  line buf "secrets store: %s" secret;
  (* Vectorize, mocked *)
  let v = V.of_any vectorize_mock in
  let* info = V.describe v in
  line buf "vectorize describe: %.0f vectors of %.0f dimensions"
    info.vector_count info.dimensions;
  let options : V.Query_options.t =
    {
      top_k = Some 3.;
      namespace = Some "docs";
      return_values = Some true;
      return_metadata = Some (Metadata_retrieval_level All);
      filter = None;
    }
  in
  let* m = V.query ~options v [ 0.5; 0.25; -1. ] in
  (match m.matches with
  | [ x ] ->
      line buf
        "vectorize query: %d match, id %s, score %.2f, namespace %s, values \
         [%s], metadata %s"
        (int_of_float m.count) x.id x.score
        (Option.value x.namespace ~default:"-")
        (match x.values with
        | Some l -> String.concat "; " (List.map string_of_float l)
        | None -> "-")
        (match x.metadata with
        | Some md ->
            String.concat ", "
              (List.map
                 (fun (k, j) -> k ^ "=" ^ show_json j)
                 (Cloudflare_runtime.String_map.bindings md))
        | None -> "-")
  | l -> line buf "vectorize query: %d matches" (List.length l));
  let* ins =
    V.insert v
      [
        {
          id = "doc-2";
          values = [ 1.; 2. ];
          namespace = None;
          metadata =
            Some
              (Cloudflare_runtime.String_map.singleton "lang" (json {|"ocaml"|}));
        };
      ]
  in
  line buf "vectorize insert, as the mock received it: %s" ins.mutation_id;
  let* got = V.get_by_ids v [ "a"; "b" ] in
  line buf "vectorize get_by_ids (Float64Array values): %s"
    (String.concat ", "
       (List.map
          (fun (x : V.Vector.t) ->
            x.id ^ ":["
            ^ String.concat ";" (List.map string_of_float x.values)
            ^ "]")
          got));
  (* Workflows, mocked *)
  let wf = Wf.of_any workflow_mock in
  let* i =
    Wf.create
      ~options:
        {
          id = Some "order-42";
          params = Some (json {|{"item":"book"}|});
          retention = None;
          location_hint = None;
        }
      wf
  in
  let* () =
    Wf.Instance.send_event i
      { type_ = "approved"; payload = json {|{"by":"bob"}|} }
  in
  let* s = Wf.Instance.status i in
  line buf "workflow: instance %s, status %s, output %s" (Wf.Instance.id i)
    (Wf.Instance_status_status.to_string s.status)
    (match s.output with Some o -> show_json o | None -> "-");
  let* r =
    Lwt.catch
      (fun () -> Lwt.map (fun () -> "resumed") (Wf.Instance.resume i))
      (function
        | Cloudflare_lwt.Error (Runtime m) -> Lwt.return ("error: " ^ m)
        | e -> Lwt.fail e)
  in
  line buf "workflow resume: %s" r;
  let* d = Wf.delete_batch wf [ "a"; "b" ] in
  line buf "workflow delete_batch: %d deleted, %d errors"
    (List.length d.deleted) (List.length d.errors);
  Lwt.return (Buffer.contents buf)

(* Bindings simulated locally by wrangler dev. *)
(* the bytes of a base64 string (atob gives one char per byte) *)
let one_pixel_png =
  Js_of_ocaml.Typed_array.String.of_uint8Array
    (Js_of_ocaml.Js.Unsafe.fun_call
       (Js_of_ocaml.Js.Unsafe.js_expr
          "(function (s) { return Uint8Array.from(atob(s), (c) => \
           c.charCodeAt(0)); })")
       [|
         Js_of_ocaml.Js.Unsafe.inject
           (Js_of_ocaml.Js.string
              "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==");
       |])

let attempt buf what f =
  Lwt.catch f (fun e ->
      line buf "%s: FAILED %s" what
        (match e with
        | Cloudflare_lwt.Error (Runtime m) -> m
        | e -> Printexc.to_string e);
      Lwt.return_unit)

let more env =
  let buf = Buffer.create 1024 in
  let run =
    Printf.sprintf "%08x" (Random.State.bits (Random.State.make_self_init ()))
  in
  let* () =
    attempt buf "hello world" (fun () ->
        let h = Env.hello env in
        let* () =
          Cloudflare_worker_bindings.Hello_world.set h ("hi from OCaml " ^ run)
        in
        let+ r = Cloudflare_worker_bindings.Hello_world.get h in
        line buf "hello world: get after set: %S (run matches: %b)" r.value
          (String.ends_with ~suffix:run r.value))
  in
  let* () =
    attempt buf "send email" (fun () ->
        let+ r =
          Cloudflare_worker_bindings.Send_email.send (Env.email env)
            {
              from = String "sender@example.com";
              subject = "Hello from OCaml";
              reply_to = None;
              headers = None;
              text = Some "Sent through the generated binding.";
              html = None;
              attachments = None;
              to_ = Some (String "recipient@example.com");
              cc = None;
              bcc = None;
            }
        in
        line buf "send email: message id %s"
          (if r.message_id = "" then "(empty)" else "present"))
  in
  let* () =
    attempt buf "pipeline" (fun () ->
        let+ () =
          Cloudflare_worker_bindings.Pipeline.send (Env.pipeline env)
            [ json {|{"event":"click","n":1}|}; json {|{"event":"view"}|} ]
        in
        line buf "pipeline: sent 2 records")
  in
  let* () =
    attempt buf "artifacts" (fun () ->
        let a = Env.artifacts env in
        let name = "repo-" ^ run in
        let* c = Cloudflare_worker_bindings.Artifacts.create a name in
        let* repo = Cloudflare_worker_bindings.Artifacts.get a name in
        let* info = Cloudflare_worker_bindings.Artifacts.Repo.info repo in
        let* l = Cloudflare_worker_bindings.Artifacts.list a in
        let* d = Cloudflare_worker_bindings.Artifacts.delete a name in
        line buf
          "artifacts: created with the right name %s (default branch %s), info \
           name %s, listed %b, deleted %b"
          (c.name = name |> string_of_bool)
          c.default_branch
          (if info.name = name then "matches" else info.name)
          (List.exists
             (fun (r :
                    Cloudflare_worker_bindings.Artifacts
                    .Repo_list_result_repos_item
                    .t) -> r.name = name)
             l.repos)
          d;
        Lwt.return_unit)
  in
  let* () =
    attempt buf "stream" (fun () ->
        let s = Env.stream env in
        let* videos =
          Cloudflare_worker_bindings.Stream.Videos.list
            (Cloudflare_worker_bindings.Stream.videos s)
        in
        let+ marks =
          Cloudflare_worker_bindings.Stream.Watermarks.list
            (Cloudflare_worker_bindings.Stream.watermarks s)
        in
        line buf "stream: %d videos, %d watermarks" (List.length videos)
          (List.length marks))
  in
  let* () =
    attempt buf "images" (fun () ->
        let+ i =
          Cloudflare_worker_bindings.Images.info (Env.images env)
            (Cloudflare_stream.of_string one_pixel_png)
        in
        line buf "images: info of a 1x1 PNG: %s"
          (Result.get_ok
             (Jsont_bytesrw.encode_string
                Cloudflare_worker_bindings.Images.Info_response.jsont i)))
  in
  Lwt.return (Buffer.contents buf)

let () =
  W.run
    ~fetch:(fun req env _ctx ->
      match W.Request.path req with
      | "/more" -> Lwt.map W.Response.text (more env)
      | _ -> Lwt.map W.Response.text (check env))
    ()
