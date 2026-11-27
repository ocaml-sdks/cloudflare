module R = Cloudflare_runtime
open Brr_io

let error_message e = Jstr.to_string (Jv.Error.message e)

let run ?base_url ~auth op =
  let r = R.to_http ?base_url ~auth op in
  let headers = Fetch.Headers.of_assoc (List.map (fun (k, v) -> (Jstr.v k, Jstr.v v)) r.headers) in
  let body = Option.map (fun b -> Fetch.Body.of_jstr (Jstr.v b)) r.body in
  let init = Fetch.Request.init ~method':(Jstr.v r.meth) ~headers ?body () in
  Fut.bind (Fetch.url ~init (Jstr.v r.url)) (function
    | Error e -> Fut.return (Error (R.Transport (error_message e)))
    | Ok resp ->
        Fut.map
          (function
            | Error e -> Error (R.Transport (error_message e))
            | Ok text ->
                (* Decoding the text in OCaml was faster than walking a parsed
                   JS value under wasm_of_ocaml (see bench/RESULTS.md). *)
                R.of_http op ~status:(Fetch.Response.status resp) (Jstr.to_string text))
          (Fetch.Body.text (Fetch.Response.as_body resp)))

let all ?base_url ~auth op =
  let rec loop acc op =
    Fut.bind (run ?base_url ~auth op) (function
      | Error e -> Fut.return (Error e)
      | Ok (page : _ R.page) -> (
          let acc = page.items :: acc in
          match R.next_page op page with
          | Some op -> loop acc op
          | None -> Fut.return (Ok (List.concat (List.rev acc)))))
  in
  loop [] op
