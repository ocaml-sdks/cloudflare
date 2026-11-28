open Js_of_ocaml
open Js_of_ocaml_lwt

type any = Js.Unsafe.any

(* null and undefined: JS loose equality, [v == null]. *)
let absent v = Js.Unsafe.equals v Js.null
let opt f v = if absent v then None else Some (f v)
let obj l = Js.Unsafe.obj (Array.of_list (List.filter_map (fun (k, v) -> Option.map (fun v -> (k, v)) v) l))
let str v = Js.to_string (Js.Unsafe.coerce v)
let js_str s = Js.Unsafe.inject (Js.string s)
let float v = Js.float_of_number (Js.Unsafe.coerce v)
let bool v = Js.to_bool (Js.Unsafe.coerce v)
let list v = Array.to_list (Js.to_array (Js.Unsafe.coerce v : any Js.js_array Js.t))
let array l = Js.Unsafe.inject (Js.array (Array.of_list l))
let bytes s = Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))
let bytes_of_buffer v = Typed_array.String.of_arrayBuffer (Js.Unsafe.coerce v)
let error msg = Cloudflare_lwt.Error (Cloudflare_runtime.Runtime msg)

let message ~what e =
  let m = if absent e then Js.Unsafe.inject Js.undefined else Js.Unsafe.get e "message" in
  if absent m then what ^ " failed" else Js.to_string (Js.Unsafe.coerce m)

let await ~what p =
  Lwt.catch
    (fun () -> Promise.to_lwt (Promise.of_any p))
    (function
      | Promise.Rejected e -> Lwt.fail (error (message ~what (Promise.error_to_any e)))
      | e -> Lwt.fail e)

(* [o[m](...args)], not [o[m].apply(o, args)] as [Js.Unsafe.meth_call]
   does: on an RPC stub (service binding, Durable Object), [o[m]] is
   itself a stub, on which [apply] would be a remote call. *)
let invoke : any -> any -> any Js.js_array Js.t -> any =
  Js.Unsafe.js_expr "(function (o, m, a) { return o[m](...a); })"

let meth_call o m args = Js.Unsafe.fun_call (Js.Unsafe.inject invoke) [| o; js_str m; Js.Unsafe.inject (Js.array args) |]

let args l =
  let rec trim = function None :: r -> trim r | l -> l in
  Array.of_list
    (List.rev_map (function Some v -> v | None -> Js.Unsafe.inject Js.undefined) (trim (List.rev l)))

let call ~what o m args =
  match meth_call o m args with
  | p -> await ~what p
  | exception Js.Js_error.Exn e -> Lwt.fail (error (message ~what (Js.Unsafe.inject (Js.Js_error.to_error e))))

let sync ~what f =
  try f () with Js.Js_error.Exn e -> raise (error (message ~what (Js.Unsafe.inject (Js.Js_error.to_error e))))

let json_global = Js.Unsafe.get Js.Unsafe.global "JSON"

let parse s = Js.Unsafe.meth_call json_global "parse" [| js_str s |]

(* For JSON.stringify:
   - ArrayBuffers and typed arrays (e.g. Float32Array vectors) as arrays of
     numbers, not as objects with numeric keys;
   - objects of runtime classes, whose properties are often getters on the
     prototype (e.g. a container exec's exitCode), which JSON.stringify
     skips: as plain objects with those values. *)
let replacer : any =
  Js.Unsafe.js_expr
    {|(function (k, v) {
  if (v instanceof ArrayBuffer) return Array.from(new Uint8Array(v));
  if (ArrayBuffer.isView(v)) return v instanceof DataView ? v : Array.from(v);
  if (v !== null && typeof v === "object" && !Array.isArray(v) && typeof v.toJSON !== "function") {
    let p = Object.getPrototypeOf(v);
    if (p !== null && p !== Object.prototype) {
      const o = {};
      for (const key in v) o[key] = v[key];
      for (; p !== null && p !== Object.prototype; p = Object.getPrototypeOf(p))
        for (const [name, d] of Object.entries(Object.getOwnPropertyDescriptors(p)))
          if (d.get && !(name in o)) { try { o[name] = v[name]; } catch (e) {} }
      return o;
    }
  }
  return v;
})|}

let stringify v =
  let s = Js.Unsafe.meth_call json_global "stringify" [| v; replacer |] in
  (* JSON.stringify(undefined) is undefined *)
  if absent s then "null" else str s

let encode codec v =
  match Jsont_bytesrw.encode_string codec v with Ok s -> parse s | Error e -> invalid_arg e

let decode ~what codec v =
  match Jsont_bytesrw.decode_string codec (stringify v) with
  | Ok x -> x
  | Error e -> raise (error (what ^ ": " ^ e))

let bytes_jsont =
  Jsont.map ~kind:"bytes"
    ~dec:(fun l -> String.init (List.length l) (fun i -> Char.chr (List.nth l i land 255)))
    ~enc:(fun s -> List.init (String.length s) (fun i -> Char.code s.[i]))
    (Jsont.list Jsont.int)

let of_json j = encode Jsont.json j
let to_json v = decode ~what:"JSON value" Jsont.json v
