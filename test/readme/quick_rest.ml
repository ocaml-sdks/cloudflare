(* The README's quick start (REST), type-checked by dune build. *)
let () =
  let client =
    Cloudflare_lwt.Client.make
      (Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN"))
  in
  Lwt_main.run
    (let open Lwt.Syntax in
     let+ zones = Cloudflare_lwt.all client (Cloudflare_api_zones.list ()) in
     List.iter
       (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name)
       zones)
