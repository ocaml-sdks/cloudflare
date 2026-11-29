(* native ZONE [PER_PAGE]: the demo, natively (curl; native_cohttp uses
   cohttp-lwt-unix).
   Token from $CLOUDFLARE_API_TOKEN_FILE or ~/.config/cloudflare/api-token. *)

let token () =
  let file =
    match Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE" with
    | Some f -> f
    | None -> Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token"
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  if Array.length Sys.argv < 2 || Array.length Sys.argv > 3 then begin
    prerr_endline "usage: native ZONE [PER_PAGE]";
    exit 2
  end;
  let zone_name = Sys.argv.(1) in
  let per_page =
    if Array.length Sys.argv > 2 then
      match float_of_string_opt Sys.argv.(2) with
      | Some n when n > 0. -> n
      | _ ->
          prerr_endline "PER_PAGE must be a positive number";
          exit 2
    else 100.
  in
  let auth = Cloudflare_runtime.Token (token ()) in
  print_string (Lwt_main.run (Demo.report ~auth ~zone_name ~per_page));
  (* TLS: certificates that must be rejected. *)
  List.iter
    (fun host ->
      let r =
        try
          Ok
            (Lwt_main.run
               (Cloudflare_lwt.run ~base_url:("https://" ^ host) ~auth:(Cloudflare_runtime.Token "not-a-token")
                  (Cloudflare_api_zones.list ())))
        with Cloudflare_lwt.Error e -> Error e
      in
      Printf.printf "TLS %-26s %s\n" host
        (match r with
        | Error (Cloudflare_runtime.Transport msg) -> "rejected: " ^ msg
        | Error e -> Format.asprintf "NOT REJECTED (got %a)" Cloudflare_runtime.pp_error e
        | Ok _ -> "NOT REJECTED"))
    [ "expired.badssl.com"; "wrong.host.badssl.com"; "self-signed.badssl.com" ]
