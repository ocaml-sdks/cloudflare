(* Cloudflare's API: groups and method names from its x-fern-* extensions,
   the {success, errors, messages, result, result_info} envelope, and the
   token permissions and plans in the documentation. *)

open Openapi_gen

(* Fields left out are Profile.default's, so that a field added to
   Profile.t does not break this profile. *)
let t : Profile.t =
  Profile.
    {
      default with
      runtime = "Cloudflare_runtime";
      runtime_library = "cloudflare-api.runtime";
      generator = "cloudflare-gen";
      api = "the Cloudflare API";
      spec = "Cloudflare's OpenAPI specification";
      group = (fun ~path:_ -> str "x-fern-sdk-group-name");
      method_name =
        (fun ~group:_ ~path:_ ~methods:_ -> str "x-fern-sdk-method-name");
      envelope =
        Some
          {
            (* {success, errors, messages, result, result_info} *)
            is_envelope =
              (fun has -> has "success" || (has "errors" && has "messages"));
            result = "result";
            page_info = "result_info";
            empty_delete_is_unit = true;
          };
      pages = [];
      link_pages = [];
      (* cloudflare-gen generates no Api: Cloudflare_runtime.Api is written
       by hand. *)
      env = None;
      credentials = None;
      retry_rules = None;
      pacing = None;
      docs =
        (fun o ->
          let token_groups = strings "x-api-token-group" o in
          let plans =
            match member "x-cfPlanAvailability" o with
            | Some (`Assoc l) ->
                List.filter_map
                  (fun (k, v) -> if v = `Bool true then Some k else None)
                  l
            | _ -> []
          in
          (if token_groups = [] then []
           else
             [
               "{b Accepted API token permissions} (at least one required){b \
                :} "
               ^ String.concat ", " token_groups
               ^ ".";
             ])
          @
          if plans = [] then []
          else [ "{b Plans:} " ^ String.concat ", " plans ^ "." ]);
      (* The same method name is often used for the account- and zone-scoped
       variants of an endpoint. *)
      scope =
        (fun ~name:_ path ->
          match String.split_on_char '/' path with
          | _ :: "accounts" :: _ -> "account"
          | _ :: "zones" :: _ -> "zone"
          | _ :: "user" :: _ -> "user"
          | _ -> "other");
      (* Each group has its own copy of the schemas it uses. *)
      external_schema = (fun _ -> None);
      (* date-time and date as Ptime values (Openapi_runtime.date_time...),
       uint32 as Openapi_runtime.Uint32.t. *)
      formats = Profile.standard_formats;
      (* Parameters' formats are members'. *)
      param_formats = (fun ~typ:_ ~format:_ -> None);
      (* Integers without format are OCaml ints (63 bits natively, 31 with
       wasm_of_ocaml). *)
      integer = `Int;
      (* All of Cloudflare's operations are under one base URL. *)
      base_url = (fun ~spec:_ _ -> None);
      (* allowReserved would change the encoding of R2's object keys. *)
      reserved_paths = false;
      (* Bodies that can be application/merge-patch+json (Workers' edits). *)
      merge_patch = Profile.content_type_merge_patch;
    }
