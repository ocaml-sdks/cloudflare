module Rt = Cloudflare_runtime
include Cloudflare_services_rest.R2.Make (Cloudflare_eio.Runner)

let get_stream t key f =
  (* A 404 of the request (not a missing bucket, and not raised by [f]). *)
  let in_f = ref false in
  match
    Cloudflare_eio.download (client t) (get_op t key) (fun d ->
        in_f := true;
        f (info_of_headers key d.headers) d.body)
  with
  | v -> Some v
  | exception Rt.Error (Rt.Api { status = 404; errors; _ })
    when (not !in_f)
         && not (Cloudflare_services_rest.Common.is_missing_container errors) ->
      None

let put_stream ?content_type ?length t key source =
  ignore
    (Cloudflare_eio.upload ?content_type ?length (client t) source
       (put_op t key))
