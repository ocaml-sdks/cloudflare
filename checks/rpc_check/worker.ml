(* Typed RPC to a TypeScript Worker (target/src/index.ts): Env.Calc is
   generated from its entrypoint class. GET / calls each method. *)
open Lwt.Syntax
module W = Cloudflare_worker

let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

let error f =
  Lwt.catch
    (fun () -> Lwt.map (fun _ -> "no error") (f ()))
    (function
      | Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return ("Cloudflare_lwt.Error: " ^ m)
      | e -> Lwt.fail e)

let check env =
  let calc = Env.calc env in
  let buf = Buffer.create 512 in
  let* s = Env.Calc.add calc 2. (2. ** 40.) in
  line buf "add 2 2^40: %.0f" s;
  let* g1 = Env.Calc.greet calc "OCaml" in
  let* g2 = Env.Calc.greet ~polite:true calc "OCaml" in
  line buf "greet: %S, polite: %S" g1 g2;
  let* m =
    Env.Calc.midpoint calc
      { x = 0.; y = 0.; label = Some "origin" }
      { x = 4.; y = 2.; label = None }
  in
  line buf "midpoint: (%g, %g) label %s" m.x m.y
    (Option.value m.label ~default:"-");
  let* a1 = Env.Calc.area calc { kind = Circle { radius = 1. } } in
  let* a2 = Env.Calc.area calc { kind = Square { side = 3. } } in
  line buf "area: circle of radius 1 %.5f, square of side 3 %g" a1 a2;
  let* w = Env.Calc.words calc "typed  RPC from OCaml" in
  line buf "words: [%s]" (String.concat "; " w);
  let* h = Env.Calc.hex calc { r = 255.; g = 128.; b = 0. } in
  line buf "hex (a type imported from another module): %s" h;
  let* e = error (fun () -> Env.Calc.fail calc "raised in TypeScript") in
  line buf "fail: %s" e;
  let* r =
    Cloudflare_worker.Service.fetch (Env.Calc.service calc)
      (W.Request.make "https://calc/")
  in
  let+ body = W.Response.body r in
  line buf "fetch through the same binding: %s" (String.trim body);
  Buffer.contents buf

let () =
  W.run ~fetch:(fun _req env _ctx -> Lwt.map W.Response.text (check env)) ()
