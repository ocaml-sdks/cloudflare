module R = Cloudflare_runtime
module Api = Cloudflare_api_r2.Objects

type t = { base_url : string option; auth : R.auth; account_id : string; bucket : string }

let v ?base_url ~auth ~account_id ~bucket () = { base_url; auth; account_id; bucket }
let run t op = Cloudflare_lwt.run ?base_url:t.base_url ~auth:t.auth op

let or_none f =
  Lwt.catch
    (fun () -> Lwt.map Option.some (f ()))
    (function Cloudflare_lwt.Error (R.Api { status = 404; _ }) -> Lwt.return None | e -> Lwt.fail e)

let info_of_object (o : Api.R2_object.t) =
  {
    Cloudflare_r2.key = Option.value ~default:"" o.key;
    size = Option.value ~default:0. o.size;
    etag = Cloudflare_r2.unquote (Option.value ~default:"" o.etag);
    content_type = Option.bind o.http_metadata (fun m -> m.content_type);
  }

(* The list response, with the delimited prefixes, which the generic page
   type does not keep. *)
type listing = { objects : Api.R2_object.t list; delimited : string list; cursor : string option; truncated : bool }

let listing_jsont =
  let info =
    Jsont.Object.map (fun delimited cursor truncated -> (delimited, cursor, truncated))
    |> Jsont.Object.mem "delimited" (Jsont.list Jsont.string) ~dec_absent:[] ~enc:(fun (d, _, _) -> d)
    |> Jsont.Object.opt_mem "cursor" Jsont.string ~enc:(fun (_, c, _) -> c)
    |> Jsont.Object.mem "is_truncated" Jsont.bool ~dec_absent:false ~enc:(fun (_, _, t) -> t)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish
  in
  Jsont.Object.map (fun objects (delimited, cursor, truncated) -> { objects; delimited; cursor; truncated })
  |> Jsont.Object.mem "result" (Jsont.list Api.R2_object.jsont) ~dec_absent:[] ~enc:(fun l -> l.objects)
  |> Jsont.Object.mem "result_info" info ~dec_absent:([], None, false) ~enc:(fun l -> (l.delimited, l.cursor, l.truncated))
  |> Jsont.Object.skip_unknown |> Jsont.Object.finish

let list ?prefix ?delimiter ?limit ?cursor t =
  let op = Api.list ~account_id:t.account_id ~bucket_name:t.bucket ?per_page:limit ?prefix ?delimiter ?cursor () in
  Lwt.map
    (fun l ->
      {
        Cloudflare_r2.objects = List.map info_of_object l.objects;
        prefixes = l.delimited;
        cursor = (if l.truncated then l.cursor else None);
      })
    (run t { op with response = R.Json listing_jsont })

(* No HEAD in the REST API: list with the key as prefix (the key itself
   sorts first). *)
let head t key =
  Lwt.map
    (fun (p : Cloudflare_r2.page) -> List.find_opt (fun (i : Cloudflare_r2.info) -> i.key = key) p.objects)
    (list ~prefix:key ~limit:1 t)

let get t key =
  or_none (fun () ->
      let op = Api.get ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key () in
      Lwt.map
        (fun (r : R.raw) ->
          let h k = List.assoc_opt k r.headers in
          ( {
              Cloudflare_r2.key;
              size = float (String.length r.body);
              etag = Cloudflare_r2.unquote (Option.value ~default:"" (h "etag"));
              content_type = h "content-type";
            },
            r.body ))
        (run t { op with response = R.Raw }))

let get_stream t key =
  Lwt.catch
    (fun () ->
      Lwt.map
        (fun (d : Cloudflare_lwt.download) ->
          let h k = List.assoc_opt k (List.map (fun (k, v) -> (String.lowercase_ascii k, v)) d.headers) in
          Some
            ( {
                Cloudflare_r2.key;
                size = Option.fold ~none:0. ~some:float_of_string (h "content-length");
                etag = Cloudflare_r2.unquote (Option.value ~default:"" (h "etag"));
                content_type = h "content-type";
              },
              d.body ))
        (Cloudflare_lwt.download ?base_url:t.base_url ~auth:t.auth
           (Api.get ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ())))
    (function Cloudflare_lwt.Error (R.Api { status = 404; _ }) -> Lwt.return None | e -> Lwt.fail e)

let put_stream ?content_type ?length t key chunks =
  Lwt.map ignore
    (Cloudflare_lwt.upload ?base_url:t.base_url ~auth:t.auth ?content_type ?length chunks
       (Api.put ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ~body:"" ()))

let put ?content_type t key body =
  Lwt.map ignore (run t (Api.put ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ?content_type ~body ()))

let delete t key =
  Lwt.map ignore
    (or_none (fun () -> run t (Api.delete ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ())))
