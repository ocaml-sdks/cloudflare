open Js_of_ocaml
module J = Cloudflare_js

type any = Js.Unsafe.any

(* Names the runtime or the JS classes of worker/shim/index.js handle
   themselves, and [then], which would make stubs look like promises. *)
let reserved =
  [
    "constructor";
    "fetch";
    "alarm";
    "queue";
    "scheduled";
    "tail";
    "tailStream";
    "trace";
    "email";
    "test";
    "connect";
    "webSocketMessage";
    "webSocketClose";
    "webSocketError";
    "then";
    "dup";
    "env";
    "ctx";
    "__proto__";
    "prototype";
    "toString";
    "valueOf";
    "hasOwnProperty";
    "isPrototypeOf";
    "propertyIsEnumerable";
    "toLocaleString";
    "__defineGetter__";
    "__defineSetter__";
    "__lookupGetter__";
    "__lookupSetter__";
  ]

let check_name fn name =
  if name = "" || List.mem name reserved then
    invalid_arg (Printf.sprintf "Cloudflare_rpc.%s: %S is reserved" fn name)

module Method = struct
  type ('a, 'b) t = { name : string; arg : 'a Jsont.t; result : 'b Jsont.t }

  let v name arg result =
    check_name "Method.v" name;
    { name; arg; result }

  let name m = m.name
end

let call_js stub name args = J.call ~what:("RPC method " ^ name) stub name args

let call stub (m : _ Method.t) arg =
  Lwt.bind (Lwt.wrap (fun () -> J.encode m.arg arg)) @@ fun arg ->
  Lwt.map
    (J.decode ~what:("result of " ^ m.name) m.result)
    (call_js stub m.name [| arg |])

type 'ctx handler = { name : string; run : 'ctx -> any array -> any Lwt.t }

let implement (m : _ Method.t) f =
  {
    name = m.name;
    run =
      (fun ctx args ->
        let arg =
          J.decode ~what:("argument of " ^ m.name) m.arg
            (if Array.length args > 0 then args.(0)
             else Js.Unsafe.inject Js.undefined)
        in
        Lwt.map (J.encode m.result) (f ctx arg));
  }

let implement_js name f =
  check_name "implement_js" name;
  { name; run = f }

let name h = h.name

let dispatch h ctx args =
  Cloudflare_stream.promise_of_lwt (Lwt.apply (h.run ctx) args)
