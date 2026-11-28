module Rt = Cloudflare_runtime
module Kv = Cloudflare_services_rest.Kv.Make (Cloudflare_eio.Runner)

module R2 = struct
  include Cloudflare_services_rest.R2.Make (Cloudflare_eio.Runner)

  let get_stream t key f =
    (* A 404 of the request, not one raised by [f]. *)
    let in_f = ref false in
    match
      Cloudflare_eio.download ?base_url:(base_url t) ~auth:(auth t) (client t) (get_op t key) (fun d ->
          in_f := true;
          f (info_of_headers key d.headers) d.body)
    with
    | v -> Some v
    | exception Rt.Error (Rt.Api { status = 404; _ }) when not !in_f -> None

  let put_stream ?content_type ?length t key source =
    ignore (Cloudflare_eio.upload ?base_url:(base_url t) ~auth:(auth t) ?content_type ?length (client t) source (put_op t key))
end

module D1 = Cloudflare_services_rest.D1.Make (Cloudflare_eio.Runner)
module Queues = Cloudflare_services_rest.Queues.Make (Cloudflare_eio.Runner)
module Ai = Cloudflare_services_rest.Ai.Make (Cloudflare_eio.Runner)
