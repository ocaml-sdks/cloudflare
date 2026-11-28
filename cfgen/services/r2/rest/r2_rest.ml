module R2 = Cloudflare_services_rest.R2.Make (Cloudflare_lwt.Runner)
include R2

let get_stream t key =
  Lwt.catch
    (fun () ->
      Lwt.map
        (fun (d : Cloudflare_lwt.download) -> Some (info_of_headers key d.headers, d.body))
        (Cloudflare_lwt.download ?base_url:(base_url t) ~auth:(auth t) (get_op t key)))
    (function Cloudflare_lwt.Error (Cloudflare_runtime.Api { status = 404; _ }) -> Lwt.return None | e -> Lwt.fail e)

let put_stream ?content_type ?length t key chunks =
  Lwt.map ignore (Cloudflare_lwt.upload ?base_url:(base_url t) ~auth:(auth t) ?content_type ?length chunks (put_op t key))
