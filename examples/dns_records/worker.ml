(* The same demo in a Worker (fetch backend). GET /?zone=NAME with an
   "Authorization: Bearer ..." header; the token is not stored. *)

open Cloudflare_worker

let fetch req _env _ctx =
  match (Request.query req "zone", Request.header req "authorization") with
  | Some zone_name, Some a when String.starts_with ~prefix:"Bearer " a ->
      let auth = Cloudflare_runtime.Token (String.sub a 7 (String.length a - 7)) in
      Lwt.map Response.text (Demo.report ~auth ~zone_name ~per_page:2.)
  | _ -> Lwt.return (Response.text ~status:400 "need ?zone= and a Bearer token\n")

let () = run ~fetch ()
