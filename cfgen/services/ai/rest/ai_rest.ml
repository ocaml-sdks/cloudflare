include Cloudflare_services_rest.Ai.Make (Cloudflare_lwt.Runner)

let stream_text t model input =
  let op = text_op t model (Cloudflare_ai.Text_stream.input input) in
  Lwt.map
    (fun (d : Cloudflare_lwt.download) ->
      let p = Cloudflare_ai.Text_stream.parser () in
      Lwt_stream.flatten (Lwt_stream.map (Cloudflare_ai.Text_stream.feed p) d.body))
    (Cloudflare_lwt.download ?base_url:(base_url t) ~auth:(auth t) op)
