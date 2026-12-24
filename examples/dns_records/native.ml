(* native ZONE [PER_PAGE]: the demo, natively (httpc, openapi-lwt's default;
   native_cohttp uses cohttp-lwt-unix). Credentials from the environment: CLOUDFLARE_API_TOKEN
   (Zone: Read and DNS: Read), or the other variables of
   Cloudflare_lwt.Client.from_env; CLOUDFLARE_LOG=debug shows the
   requests. *)

let () =
  if Array.length Sys.argv < 2 || Array.length Sys.argv > 3 then begin
    prerr_endline "usage: native ZONE [PER_PAGE]";
    exit 2
  end;
  let zone_name = Sys.argv.(1) in
  let per_page =
    if Array.length Sys.argv > 2 then (
      match float_of_string_opt Sys.argv.(2) with
      | Some n when n > 0. -> n
      | _ ->
          prerr_endline "PER_PAGE must be a positive number";
          exit 2)
    else 100.
  in
  let client =
    Cloudflare_lwt.Client.from_env ~user_agent:"dns-records-example/1.0" ()
  in
  print_string (Lwt_main.run (Demo.report ~client ~zone_name ~per_page))
