module R = Cloudflare_runtime

let run ?client ?base_url ~auth op =
  let r = R.to_http ?base_url ~auth op in
  let meth : Ezcurl.meth =
    match r.meth with
    | "GET" -> GET
    | "POST" -> POST []
    | "PUT" -> PUT
    | "PATCH" -> PATCH
    | "DELETE" -> DELETE
    | m -> HTTP_CUSTOM m
  in
  let content = Option.map (fun b -> `String b) r.body in
  match Ezcurl.http ?client ?content ~headers:r.headers ~url:r.url ~meth () with
  | Ok resp -> R.of_http ~headers:resp.headers op ~status:resp.code resp.body
  | Error (_, msg) -> Error (R.Transport msg)

let fold_pages ?client ?base_url ~auth f acc op =
  let rec loop acc op =
    match run ?client ?base_url ~auth op with
    | Error e -> Error e
    | Ok page -> (
        let acc = f acc page in
        match R.next_page op page with Some op -> loop acc op | None -> Ok acc)
  in
  loop acc op

let all ?client ?base_url ~auth op =
  Result.map
    (fun l -> List.concat (List.rev l))
    (fold_pages ?client ?base_url ~auth (fun acc (p : _ R.page) -> p.items :: acc) [] op)
