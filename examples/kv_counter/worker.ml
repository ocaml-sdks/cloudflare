(* A visit counter in Workers KV, through the Worker's KV binding, with the
   typed environment that cloudflare-gen-env generates from wrangler.toml (Env).

   GET /some/path  counts a visit to /some/path and returns the count
   GET /           lists the counts

   Each count is the value of a key, and also its metadata, which listing
   returns: the list needs no read per key. KV is eventually consistent
   and has no atomic increment, so concurrent visits can be lost; for
   exact counts, use a Durable Object. *)

open Cloudflare_worker

let ( let* ) = Lwt.bind
let prefix = "visits:"

let count kv path =
  let key = prefix ^ path in
  let* n = Kv.get kv key in
  let n = 1 + Option.value ~default:0 (Option.bind n int_of_string_opt) in
  let* () =
    Kv.put ~metadata:(Jsont.Json.number (float n)) kv key (string_of_int n)
  in
  Lwt.return n

module Kv_ext = Cloudflare_kv.Make (Kv)

let counts kv =
  let line (k : Cloudflare_kv.key) =
    let path =
      String.sub k.name (String.length prefix)
        (String.length k.name - String.length prefix)
    in
    match k.metadata with
    | Some (Jsont.Number (n, _)) -> Printf.sprintf "%6.0f  %s\n" n path
    | _ -> Printf.sprintf "     ?  %s\n" path
  in
  let* lines =
    Kv_ext.fold_keys ~prefix kv
      (fun acc k -> Lwt.return (line k :: acc))
      []
  in
  Lwt.return (String.concat "" (List.rev lines))

let fetch req env _ctx =
  let kv = Env.counts env in
  match (Request.meth req, Request.path req) with
  | ("GET" | "HEAD"), "/" -> Lwt.map Response.text (counts kv)
  | _, "/favicon.ico" -> Lwt.return (Response.text ~status:404 "")
  | ("GET" | "POST"), path ->
      let* n = count kv path in
      Lwt.return
        (Response.text
           (Printf.sprintf "%s: %d visit%s\n" path n
              (if n = 1 then "" else "s")))
  | _ -> Lwt.return (Response.text ~status:405 "Method Not Allowed\n")

let () = run ~fetch ()
