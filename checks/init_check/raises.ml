(* Raises during initialisation, before Cloudflare_worker.run. *)
let () =
  if Array.length Sys.argv >= 0 then failwith "raised during initialisation"

let () =
  Cloudflare_worker.run
    ~fetch:(fun _ _ _ ->
      Lwt.return (Cloudflare_worker.Response.text "unreachable\n"))
    ()
