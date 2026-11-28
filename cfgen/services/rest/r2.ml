module Rt = Cloudflare_runtime
module Api = Cloudflare_api_r2.Objects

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

let info_of_headers key headers =
  let h k = List.assoc_opt k (List.map (fun (k, v) -> (String.lowercase_ascii k, v)) headers) in
  {
    Cloudflare_r2.key;
    size = Option.fold ~none:0. ~some:(fun s -> Option.value ~default:0. (float_of_string_opt s)) (h "content-length");
    etag = Cloudflare_r2.unquote (Option.value ~default:"" (h "etag"));
    content_type = h "content-type";
  }

module Make (R : Rt.RUNNER) = struct
  module Io = R.Io
  include Common.Make (R)

  type t = { base_url : string option; auth : Rt.auth; account_id : string; bucket : string; client : R.client }

  let v ?base_url ~auth ~account_id ~bucket client = { base_url; auth; account_id; bucket; client }
  let base_url t = t.base_url
  let auth t = t.auth
  let client t = t.client
  let run t op = run ?base_url:t.base_url ~auth:t.auth t.client op
  let run_opt t op = run_opt ?base_url:t.base_url ~auth:t.auth t.client op
  let get_op t key = Api.get ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ()
  let put_op t key = Api.put ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ~body:"" ()
  let info_of_headers = info_of_headers

  let list ?prefix ?delimiter ?limit ?cursor t =
    let op = Api.list ~account_id:t.account_id ~bucket_name:t.bucket ?per_page:limit ?prefix ?delimiter ?cursor () in
    Io.map
      (fun l ->
        {
          Cloudflare_r2.objects = List.map info_of_object l.objects;
          prefixes = l.delimited;
          cursor = (if l.truncated then l.cursor else None);
        })
      (run t { op with response = Rt.Json listing_jsont })

  (* No HEAD in the REST API: list with the key as prefix (the key itself
     sorts first). *)
  let head t key =
    Io.map
      (fun (p : Cloudflare_r2.page) -> List.find_opt (fun (i : Cloudflare_r2.info) -> i.key = key) p.objects)
      (list ~prefix:key ~limit:1 t)

  let get t key =
    Io.map
      (Option.map (fun (r : Rt.raw) ->
           let info = info_of_headers key r.headers in
           ({ info with size = float (String.length r.body) }, r.body)))
      (run_opt t { (get_op t key) with response = Rt.Raw })

  let put ?content_type t key body =
    Io.map ignore (run t (Api.put ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ?content_type ~body ()))

  let delete t key =
    Io.map ignore (run_opt t (Api.delete ~account_id:t.account_id ~bucket_name:t.bucket ~object_key:key ()))
end
