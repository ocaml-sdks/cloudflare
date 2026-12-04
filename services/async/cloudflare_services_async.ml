module Rt = Cloudflare_runtime
open Async_kernel
module Kv = Cloudflare_services_rest.Kv.Make (Cloudflare_async.Runner)

module R2 = struct
  include Cloudflare_services_rest.R2.Make (Cloudflare_async.Runner)

  let get_stream t key =
    Deferred.map
      (Monitor.try_with ~extract_exn:true (fun () ->
           Cloudflare_async.Client.download (client t) (get_op t key)))
      ~f:(function
        | Ok (d : Cloudflare_async.download) -> Some (info_of_headers key d.headers, d)
        | Error (Rt.Error (Rt.Api { status = 404; errors; _ }))
          when not (Cloudflare_services_rest.Common.is_missing_container errors) ->
            None
        | Error e -> raise e)

  let put_stream ?content_type ?length t key chunks =
    Deferred.map ~f:ignore
      (Cloudflare_async.Client.upload ?content_type ?length (client t) chunks (put_op t key))
end

module D1 = Cloudflare_services_rest.D1.Make (Cloudflare_async.Runner)
module Queues = Cloudflare_services_rest.Queues.Make (Cloudflare_async.Runner)

module Ai = struct
  include Cloudflare_services_rest.Ai.Make (Cloudflare_async.Runner)

  let stream_text t model input =
    let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
    Deferred.map (Cloudflare_async.Client.download (client t) op) ~f:(fun d ->
        let p = Cloudflare_ai.Text_stream.parser () in
        Pipe.create_reader ~close_on_exception:true (fun writer ->
            Deferred.upon (Pipe.closed writer) (fun () -> Pipe.close_read d.body);
            let rec write_all = function
              | [] -> Deferred.return ()
              | s :: rest -> Deferred.bind (Pipe.write_if_open writer s) ~f:(fun () -> write_all rest)
            in
            Deferred.bind
              (Pipe.iter d.body ~f:(fun chunk -> write_all (Cloudflare_ai.Text_stream.feed p chunk)))
              ~f:(fun () ->
                Deferred.bind (write_all (Cloudflare_ai.Text_stream.finish p)) ~f:(fun () ->
                    Deferred.map d.transfer ~f:(function
                      | Ok () -> ()
                      | Error _ when Pipe.is_closed writer -> ()
                      | Error e -> raise (Rt.Error e))))))
end
