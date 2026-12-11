(* Workflows: a Workflow written in OCaml (Order), driven through the
   generated Workflow binding.
   /start?item=I[&flaky=1][&fatal=1]   create an instance; prints its id
   /approve?id=ID                      send it the "approved" event
   /terminate?id=ID                    terminate it
   /status?id=ID                       its status, output or error *)
open Lwt.Syntax
module W = Cloudflare_worker
module Wf = Cloudflare_worker_bindings.Workflow
module Step = Cloudflare_workflow.Step

type order = { item : string; flaky : bool; fatal : bool }

let order_jsont =
  Jsont.Object.map (fun item flaky fatal -> { item; flaky; fatal })
  |> Jsont.Object.mem "item" Jsont.string ~enc:(fun o -> o.item)
  |> Jsont.Object.mem "flaky" Jsont.bool ~dec_absent:false ~enc:(fun o ->
      o.flaky)
  |> Jsont.Object.mem "fatal" Jsont.bool ~dec_absent:false ~enc:(fun o ->
      o.fatal)
  |> Jsont.Object.finish

let approval_jsont =
  Jsont.Object.map Fun.id
  |> Jsont.Object.mem "by" Jsont.string ~enc:Fun.id
  |> Jsont.Object.finish

let () =
  Cloudflare_workflow.define "Order" ~params:order_jsont ~output:Jsont.string
    (fun _env event step ->
      let order = event.payload in
      let* reserved =
        Step.do_ step "reserve" Jsont.string (fun _ ->
            Lwt.return ("reserved " ^ order.item))
      in
      let* flaky =
        Step.do_ step "flaky" Jsont.string
          ~retries:{ limit = 3; delay = "1 second"; backoff = Some Constant }
          (fun ctx ->
            if order.flaky && ctx.attempt = 1 then failwith "transient failure"
            else
              Lwt.return (Printf.sprintf "succeeded on attempt %d" ctx.attempt))
      in
      let* () =
        if order.fatal then
          Step.do_ step "check stock" (Jsont.null ()) (fun _ ->
              raise (Cloudflare_workflow.Non_retryable "out of stock"))
        else Lwt.return_unit
      in
      let* () = Step.sleep step "cool down" "1 second" in
      let* approval =
        Step.wait_for_event step "approval" ~type_:"approved"
          ~timeout:"1 minute" approval_jsont
      in
      Step.do_ step "ship" Jsont.string (fun _ ->
          Lwt.return
            (Printf.sprintf
               "%s; flaky step %s; shipped, approved by %s (instance %s)"
               reserved flaky approval.payload event.instance_id)))

let fetch req env _ctx =
  let wf = Env.order env in
  let q k = W.Request.query req k in
  let flag k = q k = Some "1" in
  let instance () = Wf.get wf (Option.value (q "id") ~default:"") in
  Lwt.catch
    (fun () ->
      match W.Request.path req with
      | "/start" ->
          let params =
            {
              item = Option.value (q "item") ~default:"book";
              flaky = flag "flaky";
              fatal = flag "fatal";
            }
          in
          let+ i =
            Wf.create wf
              ~options:
                {
                  id = None;
                  params =
                    Some
                      (Cloudflare_js.to_json
                         (Cloudflare_js.encode order_jsont params));
                  retention = None;
                  location_hint = None;
                }
          in
          W.Response.text (Wf.Instance.id i ^ "\n")
      | "/approve" ->
          let* i = instance () in
          let+ () =
            Wf.Instance.send_event i
              {
                type_ = "approved";
                payload =
                  Cloudflare_js.to_json
                    (Cloudflare_js.encode approval_jsont "bob");
              }
          in
          W.Response.text "sent\n"
      | "/terminate" ->
          let* i = instance () in
          let+ () = Wf.Instance.terminate i in
          W.Response.text "terminated\n"
      | "/status" ->
          let* i = instance () in
          let+ s = Wf.Instance.status i in
          W.Response.text
            (Printf.sprintf "%s%s%s\n"
               (Wf.Instance_status_status.to_string s.status)
               (match s.output with
               | Some o ->
                   " "
                   ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json o)
               | None -> "")
               (match s.error with
               | Some e -> Printf.sprintf " %s: %s" e.name e.message
               | None -> ""))
      | _ -> Lwt.return (W.Response.text ~status:404 "not found\n"))
    (function
      | Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return (W.Response.text ~status:500 ("error: " ^ m ^ "\n"))
      | e -> Lwt.fail e)

let () = W.run ~fetch ()
