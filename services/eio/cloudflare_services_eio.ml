module Rt = Cloudflare_runtime
module Kv = Cloudflare_services_rest.Kv.Make (Cloudflare_eio.Runner)

module R2 = struct
  include Cloudflare_services_rest.R2.Make (Cloudflare_eio.Runner)

  let get_stream t key f =
    (* A 404 of the request (not a missing bucket, and not raised by [f]). *)
    let in_f = ref false in
    match
      Cloudflare_eio.Client.download (client t) (get_op t key) (fun d ->
          in_f := true;
          f (info_of_headers key d.headers) d.body)
    with
    | v -> Some v
    | exception Rt.Error (Rt.Api { status = 404; errors; _ })
      when (not !in_f) && not (List.exists (fun (m : Rt.message) -> m.code = 10006) errors) ->
        None

  let put_stream ?content_type ?length t key source =
    ignore (Cloudflare_eio.Client.upload ?content_type ?length (client t) source (put_op t key))
end

module D1 = Cloudflare_services_rest.D1.Make (Cloudflare_eio.Runner)
module Queues = Cloudflare_services_rest.Queues.Make (Cloudflare_eio.Runner)

module Ai = struct
  include Cloudflare_services_rest.Ai.Make (Cloudflare_eio.Runner)

  let stream_text t model input f =
    let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
    Cloudflare_eio.Client.download (client t) op (fun d ->
        let p = Cloudflare_ai.Text_stream.parser () in
        let buf = Cstruct.create 65536 in
        let rec loop () =
          match Eio.Flow.single_read d.body buf with
          | n ->
              List.iter f (Cloudflare_ai.Text_stream.feed p (Cstruct.to_string ~len:n buf));
              loop ()
          | exception End_of_file -> List.iter f (Cloudflare_ai.Text_stream.finish p)
        in
        loop ())
end
