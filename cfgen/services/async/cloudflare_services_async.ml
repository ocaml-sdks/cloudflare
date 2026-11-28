module Rt = Cloudflare_runtime
open Async_kernel
module Kv = Cloudflare_services_rest.Kv.Make (Cloudflare_async.Runner)

module R2 = struct
  include Cloudflare_services_rest.R2.Make (Cloudflare_async.Runner)

  let get_stream t key =
    Deferred.map
      (Monitor.try_with ~extract_exn:true (fun () ->
           Cloudflare_async.download ?base_url:(base_url t) ~auth:(auth t) (get_op t key)))
      ~f:(function
        | Ok (d : Cloudflare_async.download) -> Some (info_of_headers key d.headers, d)
        | Error (Rt.Error (Rt.Api { status = 404; _ })) -> None
        | Error e -> raise e)

  let put_stream ?content_type ?length t key chunks =
    Deferred.map ~f:ignore
      (Cloudflare_async.upload ?base_url:(base_url t) ~auth:(auth t) ?content_type ?length chunks (put_op t key))
end

module D1 = Cloudflare_services_rest.D1.Make (Cloudflare_async.Runner)
module Queues = Cloudflare_services_rest.Queues.Make (Cloudflare_async.Runner)
module Ai = struct
  include Cloudflare_services_rest.Ai.Make (Cloudflare_async.Runner)

  let stream_text t model input =
    let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
    Deferred.map (Cloudflare_async.download ?base_url:(base_url t) ~auth:(auth t) op) ~f:(fun d ->
        let p = Cloudflare_ai.Text_stream.parser () in
        Pipe.concat_map_list d.body ~f:(Cloudflare_ai.Text_stream.feed p))
end
