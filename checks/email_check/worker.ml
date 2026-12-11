(* Email: an email handler (messages delivered locally with POST
   /cdn-cgi/local/email?from=…&to=…, the raw message as the body), and
   sending.
   The handler records each message in KV, then, by subject: "reject me"
   rejects it, "forward me" forwards it, "reply me" replies.
   /last   what the handler recorded last
   /send   send a message built with Cloudflare_email_message.make *)
open Lwt.Syntax
module W = Cloudflare_worker

(* Addresses: local defaults, or (deployed) the variables FORWARD_TO and
   SEND_TO, verified destination addresses of the account, and SEND_FROM,
   an address of the zone. *)
let address env name default = Option.value (W.var env name) ~default

let () =
  Cloudflare_email.handle (fun msg env _ctx ->
      let subject =
        Option.value (Cloudflare_email.header msg "subject") ~default:""
      in
      let* raw = Cloudflare_email.raw_string msg in
      let* action =
        match subject with
        | "reject me" ->
            Cloudflare_worker_bindings.Incoming_email.set_reject msg
              "rejected by OCaml";
            Lwt.return "rejected"
        | "forward me" ->
            let+ r =
              Cloudflare_email.forward
                ~headers:[ ("X-Forwarded-By", "OCaml") ]
                msg
                (address env "FORWARD_TO" "archive@example.com")
            in
            "forwarded ("
            ^ (match r with
              | Some r ->
                  "message id "
                  ^ if r.message_id = "" then "empty" else "present"
              | None -> "no result")
            ^ ")"
        | "reply me" ->
            let+ r =
              Cloudflare_worker_bindings.Incoming_email.reply msg
                {
                  from =
                    String (Cloudflare_worker_bindings.Incoming_email.to_ msg);
                  subject = "Re: " ^ subject;
                  reply_to = None;
                  headers = None;
                  text = Some "Thanks, from OCaml.";
                  html = None;
                  attachments = None;
                }
            in
            "replied (message id "
            ^ (if r.message_id = "" then "empty" else "present")
            ^ ")"
        | _ -> Lwt.return "kept"
      in
      Cloudflare_worker.Kv.put (Env.kv env) "last"
        (Printf.sprintf
           "from %s to %s, subject %S, %d headers, raw size %.0f (%d bytes \
            read), can be forwarded %b: %s"
           (Cloudflare_worker_bindings.Incoming_email.from msg)
           (Cloudflare_worker_bindings.Incoming_email.to_ msg)
           subject
           (List.length (Cloudflare_email.headers msg))
           (Cloudflare_worker_bindings.Incoming_email.raw_size msg)
           (String.length raw)
           (Cloudflare_worker_bindings.Incoming_email.can_be_forwarded msg)
           action))

let fetch req env _ctx =
  let from = address env "SEND_FROM" "sender@example.com"
  and to_ = address env "SEND_TO" "someone@example.com" in
  match W.Request.path req with
  | "/last" ->
      Lwt.map
        (fun v ->
          W.Response.text (Option.value v ~default:"nothing yet" ^ "\n"))
        (Cloudflare_worker.Kv.get (Env.kv env) "last")
  | "/send" ->
      let raw =
        String.concat "\r\n"
          [
            "From: " ^ from;
            "To: " ^ to_;
            "Subject: built in OCaml";
            (* A message id in the sender's domain. *)
            Printf.sprintf "Message-ID: <ocaml-cloudflare-email-check-%08x@%s>"
              (Random.State.bits (Random.State.make_self_init ()))
              (match String.index_opt from '@' with
              | Some i -> String.sub from (i + 1) (String.length from - i - 1)
              | None -> "example.com");
            "Content-Type: text/plain";
            "";
            "Hello from Cloudflare_email_message.make.";
          ]
      in
      let+ r =
        Cloudflare_worker_bindings.Send_email.send_message (Env.send env)
          (Cloudflare_email_message.make ~from ~to_ raw)
      in
      W.Response.text
        (Printf.sprintf "send_message: message id %s\n"
           (if r.message_id = "" then "empty" else "present"))
  | _ -> Lwt.return (W.Response.text ~status:404 "not found\n")

let () = W.run ~fetch ()
