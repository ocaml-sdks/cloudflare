open Js_of_ocaml
module J = Cloudflare_js

type any = Js.Unsafe.any
type t = any

let create () =
  J.sync ~what:"HTMLRewriter" (fun () ->
      Js.Unsafe.new_obj (Js.Unsafe.get Js.Unsafe.global "HTMLRewriter") [||])

type content =
  | Text of string
  | Html of string
  | Stream of { stream : Cloudflare_stream.t; html : bool }

let html_option b = J.obj [ ("html", Some (Js.Unsafe.inject (Js.bool b))) ]

let content_args ?(strings_only = false) = function
  | Text s -> [| J.js_str s; html_option false |]
  | Html s -> [| J.js_str s; html_option true |]
  | Stream { stream; html } ->
      if strings_only then
        invalid_arg
          "Cloudflare_html_rewriter: stream content is not allowed here";
      [| Cloudflare_stream.to_any stream; html_option html |]

let call o m args =
  J.sync ~what:("HTMLRewriter " ^ m) (fun () -> ignore (J.meth_call o m args))

let insert ?strings_only o m c = call o m (content_args ?strings_only c)
let opt_str v = J.opt J.str v

(* A handler's result: nothing if its thread already terminated (no
   promise), else a promise that the rewriter waits for. *)
let handler f =
  Js.Unsafe.inject
    (Js.Unsafe.callback_with_arity 1 (fun (x : any) ->
         let t = Lwt.apply f x in
         match Lwt.state t with
         | Lwt.Return () -> Js.Unsafe.inject Js.undefined
         | Lwt.Fail e ->
             Js.Js_error.raise_
               (Js.Js_error.of_error
                  (Js.Unsafe.coerce (Cloudflare_stream.js_error_of_exn e)))
         | Lwt.Sleep -> Cloudflare_stream.promise_of_lwt t))

module End_tag = struct
  type t = any

  let name e = J.str (Js.Unsafe.get e "name")

  let set_name e n =
    J.sync ~what:"HTMLRewriter EndTag.name" (fun () ->
        Js.Unsafe.set e "name" (Js.string n))

  let before e c = insert e "before" c
  let after e c = insert e "after" c
  let remove e = call e "remove" [||]
end

module Element = struct
  type t = any

  let tag_name e = J.str (Js.Unsafe.get e "tagName")

  let set_tag_name e n =
    J.sync ~what:"HTMLRewriter Element.tagName" (fun () ->
        Js.Unsafe.set e "tagName" (Js.string n))

  let namespace_uri e = J.str (Js.Unsafe.get e "namespaceURI")
  let array_from = Js.Unsafe.get (Js.Unsafe.get Js.Unsafe.global "Array") "from"

  let attributes e =
    J.sync ~what:"HTMLRewriter Element.attributes" (fun () ->
        List.map
          (fun pair ->
            match J.list pair with
            | [ k; v ] -> (J.str k, J.str v)
            | _ -> assert false)
          (J.list
             (Js.Unsafe.fun_call array_from [| Js.Unsafe.get e "attributes" |])))

  let attribute e k =
    J.sync ~what:"HTMLRewriter Element.getAttribute" (fun () ->
        opt_str (J.meth_call e "getAttribute" [| J.js_str k |]))

  let has_attribute e k =
    J.sync ~what:"HTMLRewriter Element.hasAttribute" (fun () ->
        J.bool (J.meth_call e "hasAttribute" [| J.js_str k |]))

  let set_attribute e k v = call e "setAttribute" [| J.js_str k; J.js_str v |]
  let remove_attribute e k = call e "removeAttribute" [| J.js_str k |]
  let before e c = insert e "before" c
  let after e c = insert e "after" c
  let prepend e c = insert e "prepend" c
  let append e c = insert e "append" c
  let replace e c = insert e "replace" c
  let set_inner_content e c = insert e "setInnerContent" c
  let remove e = call e "remove" [||]
  let remove_and_keep_content e = call e "removeAndKeepContent" [||]
  let removed e = J.bool (Js.Unsafe.get e "removed")
  let on_end_tag e f = call e "onEndTag" [| handler f |]
end

module Text_chunk = struct
  type t = any

  let text c = J.str (Js.Unsafe.get c "text")
  let last_in_text_node c = J.bool (Js.Unsafe.get c "lastInTextNode")
  let before c x = insert c "before" x
  let after c x = insert c "after" x
  let replace c x = insert c "replace" x
  let remove c = call c "remove" [||]
  let removed c = J.bool (Js.Unsafe.get c "removed")
end

module Comment = struct
  type t = any

  let text c = J.str (Js.Unsafe.get c "text")

  let set_text c s =
    J.sync ~what:"HTMLRewriter Comment.text" (fun () ->
        Js.Unsafe.set c "text" (Js.string s))

  let before c x = insert ~strings_only:true c "before" x
  let after c x = insert ~strings_only:true c "after" x
  let replace c x = insert ~strings_only:true c "replace" x
  let remove c = call c "remove" [||]
  let removed c = J.bool (Js.Unsafe.get c "removed")
end

module Doctype = struct
  type t = any

  let name d = opt_str (Js.Unsafe.get d "name")
  let public_id d = opt_str (Js.Unsafe.get d "publicId")
  let system_id d = opt_str (Js.Unsafe.get d "systemId")
end

module Document_end = struct
  type t = any

  let append d c = insert ~strings_only:true d "append" c
end

let handlers l = J.obj (List.map (fun (k, f) -> (k, Option.map handler f)) l)

let on ?element ?comments ?text selector rw =
  J.sync ~what:"HTMLRewriter.on" (fun () ->
      J.meth_call rw "on"
        [|
          J.js_str selector;
          handlers
            [ ("element", element); ("comments", comments); ("text", text) ];
        |])

let on_document ?doctype ?comments ?text ?end_ rw =
  J.sync ~what:"HTMLRewriter.onDocument" (fun () ->
      J.meth_call rw "onDocument"
        [|
          handlers
            [
              ("doctype", doctype);
              ("comments", comments);
              ("text", text);
              ("end", end_);
            ];
        |])

let transform rw (r : Cloudflare_worker.response) : Cloudflare_worker.response =
  Js.Unsafe.coerce
    (J.sync ~what:"HTMLRewriter.transform" (fun () ->
         J.meth_call rw "transform" [| Js.Unsafe.inject r |]))
