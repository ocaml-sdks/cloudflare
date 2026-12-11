(* Service bindings (the Worker is bound to itself as SELF) and the Cache
   API. GET / runs the scenario and prints one line per check. *)
open Lwt.Syntax
module W = Cloudflare_worker
module Rpc = Cloudflare_rpc

type pair = { a : float; b : float }

let pair_jsont =
  Jsont.Object.map (fun a b -> { a; b })
  |> Jsont.Object.mem "a" Jsont.number ~enc:(fun p -> p.a)
  |> Jsont.Object.mem "b" Jsont.number ~enc:(fun p -> p.b)
  |> Jsont.Object.finish

(* The Worker's RPC methods. *)
let greet = Rpc.Method.v "greet" Jsont.string Jsont.string
let add = Rpc.Method.v "add" pair_jsont Jsont.number
let fail = Rpc.Method.v "fail" Jsont.string (Jsont.null ())

let methods =
  [
    Rpc.implement greet (fun (env, _ctx) name ->
        Lwt.return (Env.greeting env ^ ", " ^ name));
    Rpc.implement add (fun _ p -> Lwt.return (p.a +. p.b));
    Rpc.implement fail (fun _ msg -> failwith msg);
  ]

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

let error_message f =
  Lwt.catch
    (fun () -> Lwt.map (fun _ -> "no error") (f ()))
    (function
      | Cloudflare_lwt.Error (Runtime msg) ->
          Lwt.return ("Cloudflare_lwt.Error: " ^ msg)
      | e -> Lwt.return ("other: " ^ Printexc.to_string e))

let cache_check buf =
  let c = W.Cache.default () in
  let run =
    Printf.sprintf "%08x" (Random.State.bits (Random.State.make_self_init ()))
  in
  let req () =
    W.Request.make ("https://ocaml-cloudflare-svc-check.example/cached/" ^ run)
  in
  let* m0 = W.Cache.match_ c (req ()) in
  let* () =
    W.Cache.put c (req ())
      (W.Response.text
         ~headers:[ ("Cache-Control", "max-age=60"); ("X-Run", run) ]
         "cached body")
  in
  let* m1 = W.Cache.match_ c (req ()) in
  let* hit =
    match m1 with
    | None -> Lwt.return "miss"
    | Some r ->
        let+ body = W.Response.body r in
        Printf.sprintf "hit %S, X-Run matches: %b" body
          (W.Response.header r "X-Run" = Some run)
  in
  let* d1 = W.Cache.delete c (req ()) in
  let* d2 = W.Cache.delete c (req ()) in
  let* m2 = W.Cache.match_ c (req ()) in
  line buf
    "cache: before put %s; after put %s; delete %b then %b; after delete %s"
    (if m0 = None then "miss" else "hit")
    hit d1 d2
    (if m2 = None then "miss" else "hit");
  let* named = W.Cache.open_ "ocaml-cloudflare" in
  let* () =
    W.Cache.put named (req ())
      (W.Response.text ~headers:[ ("Cache-Control", "max-age=60") ] "named")
  in
  let* in_named = W.Cache.match_ named (req ()) in
  let* in_default = W.Cache.match_ c (req ()) in
  let* _ = W.Cache.delete named (req ()) in
  line buf "named cache: in it %b, in the default cache %b" (in_named <> None)
    (in_default <> None);
  Lwt.return_unit

let scenario env =
  let self = Env.self env in
  let buf = Buffer.create 1024 in
  let* r =
    Cloudflare_worker.Service.fetch self
      (W.Request.make ~meth:"PUT"
         ~headers:[ ("X-Test", "1") ]
         ~body:"payload" "https://self/echo")
  in
  let* body = W.Response.body r in
  line buf "fetch through the binding: [%d] %s" (W.Response.status r) body;
  let* g = Cloudflare_worker.Service.call self greet "OCaml" in
  line buf "greet: %s" g;
  let* s = Cloudflare_worker.Service.call self add { a = 2. ** 40.; b = 1. } in
  line buf "add 2^40 1: %.0f" s;
  let* e =
    error_message (fun () ->
        Cloudflare_worker.Service.call self fail "raised by the method")
  in
  line buf "fail: %s" e;
  let* j =
    Cloudflare_worker.Service.call_js self "greet"
      [| Cloudflare_js.js_str "JS" |]
  in
  line buf "call_js greet: %s" (Cloudflare_js.str j);
  let* e =
    error_message (fun () -> Cloudflare_worker.Service.call_js self "nope" [||])
  in
  line buf "unknown method: %s" e;
  let* () = cache_check buf in
  Lwt.return (Buffer.contents buf)

let () =
  W.run ~methods
    ~fetch:(fun req env _ctx ->
      match W.Request.path req with
      | "/" -> Lwt.map W.Response.text (scenario env)
      | "/echo" ->
          let+ body = W.Request.body req in
          W.Response.text
            (Printf.sprintf "%s %s, X-Test %s, body %S" (W.Request.meth req)
               (W.Request.path req)
               (Option.value ~default:"-" (W.Request.header req "X-Test"))
               body)
      | _ -> Lwt.return (W.Response.text ~status:404 "not found\n"))
    ()
