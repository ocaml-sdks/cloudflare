(* zone_settings ZONE_ID: decode a zone's settings (GET /zones/{id}/settings),
   a union of about 60 kinds of settings tagged by "id", and report the ones
   no case matched.
   Read-only. Token from $CLOUDFLARE_API_TOKEN_FILE or ~/.config/cloudflare/api-token. *)

module S = Cloudflare_api_zones.Settings

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)

let () =
  let auth = Cloudflare_runtime.Token (token ()) in
  match
    Lwt_main.run
      (Cloudflare_lwt.run
         (Cloudflare_lwt.Client.make auth)
         (S.list ~zone_id:Sys.argv.(1) ()))
  with
  | items ->
      let others =
        List.filter
          (fun (i : S.List_result_item.t) ->
            match i.id with Other _ -> true | _ -> false)
          items
      in
      Printf.printf
        "%d settings decoded; %d as Other (no alternative matched)\n"
        (List.length items) (List.length others);
      List.iter
        (fun (i : S.List_result_item.t) ->
          match i.id with
          | Other j ->
              (* Other keeps the unknown object whole, its "id" included. *)
              let id =
                match j with
                | Jsont.Object (mems, _) -> (
                    match List.find_opt (fun ((n, _), _) -> n = "id") mems with
                    | Some (_, Jsont.String (s, _)) -> s
                    | _ -> "?")
                | _ -> "?"
              in
              Printf.printf "  Other: id %s\n" id
          | _ -> ())
        others
  | exception Cloudflare_lwt.Error e ->
      Format.printf "%a@." Cloudflare_runtime.pp_error e
