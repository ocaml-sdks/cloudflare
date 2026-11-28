(* The README's quick start (REST), type-checked by dune build. *)
let () =
  let auth = Cloudflare_runtime.Token (Sys.getenv "CLOUDFLARE_API_TOKEN") in
  Lwt_main.run
    (let open Lwt.Syntax in
     let+ zones = Cloudflare_lwt.all ~auth (Cloudflare_api_zones.list ()) in
     List.iter (fun (z : Cloudflare_api_zones.Zone.t) -> print_endline z.name) zones)
