open Js_of_ocaml
open Js_of_ocaml_lwt

type any = Js.Unsafe.any

(* null and undefined: JS loose equality, [v == null]. *)
let absent v = Js.Unsafe.equals v Js.null
let opt f v = if absent v then None else Some (f v)

let obj l =
  Js.Unsafe.obj
    (Array.of_list
       (List.filter_map (fun (k, v) -> Option.map (fun v -> (k, v)) v) l))

let str v = Js.to_string (Js.Unsafe.coerce v)
let js_str s = Js.Unsafe.inject (Js.string s)
let float v = Js.float_of_number (Js.Unsafe.coerce v)
let bool v = Js.to_bool (Js.Unsafe.coerce v)

let list v =
  Array.to_list (Js.to_array (Js.Unsafe.coerce v : any Js.js_array Js.t))

let array l = Js.Unsafe.inject (Js.array (Array.of_list l))

let bytes s =
  Js.Unsafe.inject (Typed_array.Bytes.to_uint8Array (Bytes.of_string s))

let bytes_of_buffer v = Typed_array.String.of_arrayBuffer (Js.Unsafe.coerce v)
let error msg = Cloudflare_lwt.Error (Cloudflare_runtime.Runtime msg)

let message ~what e =
  if absent e then what ^ " failed"
  else if Js.to_string (Js.typeof e) = "string" then str e
  else
    let m = Js.Unsafe.get e "message" in
    if Js.to_string (Js.typeof m) = "string" then str m else what ^ " failed"

let await ~what p =
  Lwt.catch
    (fun () -> Promise.to_lwt (Promise.of_any p))
    (function
      | Promise.Rejected e ->
          Lwt.fail (error (message ~what (Promise.error_to_any e)))
      | e -> Lwt.fail e)

(* [o[m](...args)], not [o[m].apply(o, args)] as [Js.Unsafe.meth_call]
   does: on an RPC stub (service binding, Durable Object), [o[m]] is
   itself a stub, on which [apply] would be a remote call. *)
let invoke : any -> any -> any Js.js_array Js.t -> any =
  Js.Unsafe.js_expr "(function (o, m, a) { return o[m](...a); })"

let meth_call o m args =
  Js.Unsafe.fun_call (Js.Unsafe.inject invoke)
    [| o; js_str m; Js.Unsafe.inject (Js.array args) |]

let args l =
  let rec trim = function None :: r -> trim r | l -> l in
  Array.of_list
    (List.rev_map
       (function Some v -> v | None -> Js.Unsafe.inject Js.undefined)
       (trim (List.rev l)))

let call ~what o m args =
  match meth_call o m args with
  | p -> await ~what p
  | exception Js.Js_error.Exn e ->
      Lwt.fail
        (error (message ~what (Js.Unsafe.inject (Js.Js_error.to_error e))))

let sync ~what f =
  try f ()
  with Js.Js_error.Exn e ->
    raise (error (message ~what (Js.Unsafe.inject (Js.Js_error.to_error e))))

(* JS values that stand for JSON go through JSON.parse and JSON.stringify,
   not Js_of_ocaml.Json, which (de)serialises OCaml values. *)
let json_global = Js.Unsafe.get Js.Unsafe.global "JSON"

(* For JSON.parse: revive marked base64 byte wrappers emitted by [bytes_jsont]
   into real Uint8Array instances for runtime APIs. *)
let reviver : any =
  Js.Unsafe.js_expr
    {|(function (k, v) {
  if (v !== null && typeof v === "object" && !Array.isArray(v) && typeof v.__cf_bytes__ === "string" && Object.keys(v).length === 1) {
    const bin = atob(v.__cf_bytes__);
    const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  }
  return v;
})|}

let parse s =
  sync ~what:"JSON.parse" (fun () ->
      Js.Unsafe.meth_call json_global "parse" [| js_str s; reviver |])

(* For JSON.stringify:
   - ArrayBuffers and typed arrays (including DataView) as arrays of numbers,
     not as objects with numeric keys;
   - objects of runtime classes, whose properties are often getters on the
     prototype (e.g. a container exec's exitCode), which JSON.stringify
     skips: as plain objects with those values. *)
let replacer : any =
  Js.Unsafe.js_expr
    {|(function (k, v) {
  if (v instanceof ArrayBuffer) return Array.from(new Uint8Array(v));
  if (ArrayBuffer.isView(v)) return Array.from(v instanceof DataView ? new Uint8Array(v.buffer, v.byteOffset, v.byteLength) : v);
  if (v !== null && typeof v === "object" && !Array.isArray(v) && typeof v.toJSON !== "function") {
    let p = Object.getPrototypeOf(v);
    if (p !== null && p !== Object.prototype) {
      const o = {};
      for (const key in v) { try { o[key] = v[key]; } catch (e) {} }
      for (; p !== null && p !== Object.prototype; p = Object.getPrototypeOf(p))
        for (const [name, d] of Object.entries(Object.getOwnPropertyDescriptors(p)))
          if (d.get && !(name in o)) { try { o[name] = v[name]; } catch (e) {} }
      return o;
    }
  }
  return v;
})|}

let stringify v =
  sync ~what:"JSON.stringify" (fun () ->
      let s = Js.Unsafe.meth_call json_global "stringify" [| v; replacer |] in
      (* JSON.stringify(undefined) is undefined *)
      if absent s then "null" else str s)

let encode codec v =
  match
    Cloudflare_runtime.Tagged.protect (fun () ->
        Jsont_bytesrw.encode_string' codec v)
  with
  | Ok s -> parse s
  | Error e -> invalid_arg (Cloudflare_runtime.json_error e)

let decode ~what codec v =
  match
    Cloudflare_runtime.Tagged.protect (fun () ->
        Jsont_bytesrw.decode_string' codec (stringify v))
  with
  | Ok x -> x
  | Error e -> raise (error (what ^ ": " ^ Cloudflare_runtime.json_error e))

(* Standard base64 encoding/decoding for [bytes_jsont]. *)
let b64_alphabet =
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

let base64_encode s =
  let n = String.length s in
  let out = Bytes.create ((n + 2) / 3 * 4) in
  let rec loop i j =
    if i >= n then Bytes.unsafe_to_string out
    else
      let b0 = Char.code s.[i] in
      let b1 = if i + 1 < n then Char.code s.[i + 1] else 0 in
      let b2 = if i + 2 < n then Char.code s.[i + 2] else 0 in
      let triple = (b0 lsl 16) lor (b1 lsl 8) lor b2 in
      Bytes.unsafe_set out j b64_alphabet.[(triple lsr 18) land 63];
      Bytes.unsafe_set out (j + 1) b64_alphabet.[(triple lsr 12) land 63];
      Bytes.unsafe_set out (j + 2)
        (if i + 1 < n then b64_alphabet.[(triple lsr 6) land 63] else '=');
      Bytes.unsafe_set out (j + 3)
        (if i + 2 < n then b64_alphabet.[triple land 63] else '=');
      loop (i + 3) (j + 4)
  in
  loop 0 0

let base64_val = function
  | 'A' .. 'Z' as c -> Char.code c - Char.code 'A'
  | 'a' .. 'z' as c -> Char.code c - Char.code 'a' + 26
  | '0' .. '9' as c -> Char.code c - Char.code '0' + 52
  | '+' -> 62
  | '/' -> 63
  | _ -> -1

let base64_decode s =
  let n = String.length s in
  if n mod 4 <> 0 then invalid_arg "base64_decode: invalid length";
  let pad =
    if n = 0 then 0
    else if s.[n - 1] = '=' then if s.[n - 2] = '=' then 2 else 1
    else 0
  in
  let out = Bytes.create ((n / 4 * 3) - pad) in
  let rec loop i j =
    if i >= n then Bytes.unsafe_to_string out
    else
      let a = base64_val s.[i] in
      let b = base64_val s.[i + 1] in
      let c = if s.[i + 2] = '=' then 0 else base64_val s.[i + 2] in
      let d = if s.[i + 3] = '=' then 0 else base64_val s.[i + 3] in
      if a < 0 || b < 0 || c < 0 || d < 0 then
        invalid_arg "base64_decode: invalid character";
      let triple = (a lsl 18) lor (b lsl 12) lor (c lsl 6) lor d in
      Bytes.unsafe_set out j (Char.chr ((triple lsr 16) land 255));
      if j + 1 < Bytes.length out then
        Bytes.unsafe_set out (j + 1) (Char.chr ((triple lsr 8) land 255));
      if j + 2 < Bytes.length out then
        Bytes.unsafe_set out (j + 2) (Char.chr (triple land 255));
      loop (i + 4) (j + 3)
  in
  loop 0 0

let bytes_of_int_list l =
  let b = Bytes.create (List.length l) in
  List.iteri (fun i x -> Bytes.unsafe_set b i (Char.chr (x land 255))) l;
  Bytes.unsafe_to_string b

let bytes_jsont =
  let dec_array =
    Jsont.map ~kind:"bytes" ~dec:bytes_of_int_list (Jsont.list Jsont.int)
  in
  let dec_obj =
    Jsont.Object.map ~kind:"bytes" base64_decode
    |> Jsont.Object.mem "__cf_bytes__" Jsont.string ~enc:base64_encode
    |> Jsont.Object.finish
  in
  Jsont.any ~kind:"bytes" ~dec_array ~dec_object:dec_obj
    ~enc:(fun _ -> dec_obj)
    ()

let of_json j = encode Jsont.json j
let to_json v = decode ~what:"JSON value" Jsont.json v
