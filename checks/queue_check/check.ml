(* Produce through the REST API, then consume as an HTTP pull consumer (the
   queue needs one), for any I/O library. Retries one message once. *)

module type Q = sig
  include Cloudflare_queues.Producer

  type lease

  val pull :
    ?batch_size:int ->
    ?visibility_timeout_ms:int ->
    t ->
    (Cloudflare_queues.message * lease) list Io.t

  val ack : ?retry:(lease * int option) list -> t -> lease list -> unit Io.t
end

let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)

let describe : Cloudflare_queues.body -> string = function
  | `Text s -> Printf.sprintf "text %S" s
  | `Json j ->
      "json " ^ Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)
  | `Bytes _ -> "bytes"

module Make
    (Q : Q)
    (Sleep : sig
      val sleep : float -> unit Q.Io.t
    end) =
struct
  let ( let* ) = Q.Io.bind

  let run q =
    let* () = Q.send q (`Text "hello") in
    let* () = Q.send q (`Json (json {|{"n":1,"s":"hé"}|})) in
    let* () =
      Q.send_batch q
        [ `Json (json {|{"batch":1}|}); `Json (json {|{"batch":2}|}) ]
    in
    let* () = Q.send q (`Text "retry-me") in
    print_endline "sent 5 messages";
    (* Pull until everything (and the retry) has been seen, for up to ~60 s. *)
    let rec loop seen retried tries =
      if (List.length seen >= 6 && retried) || tries = 0 then Q.Io.return seen
      else
        let* batch = Q.pull ~batch_size:10 ~visibility_timeout_ms:10000 q in
        let to_retry, to_ack =
          List.partition
            (fun ((m : Cloudflare_queues.message), _) ->
              m.body = `Text "retry-me" && m.attempts = 1)
            batch
        in
        let* () =
          if batch = [] then Q.Io.return ()
          else
            Q.ack
              ~retry:(List.map (fun (_, l) -> (l, None)) to_retry)
              q (List.map snd to_ack)
        in
        let seen =
          seen
          @ List.map
              (fun ((m : Cloudflare_queues.message), _) ->
                Printf.sprintf "attempt %d, %s" m.attempts (describe m.body))
              batch
        in
        let* () = if batch = [] then Sleep.sleep 2. else Q.Io.return () in
        loop seen (retried || to_retry <> []) (tries - 1)
    in
    let* seen = loop [] false 30 in
    List.iter (fun s -> print_endline ("  " ^ s)) (List.sort compare seen);
    Q.Io.return ()
end

let token () =
  let file =
    Option.value
      ~default:
        (Filename.concat (Sys.getenv "HOME") ".config/cloudflare/api-token")
      (Sys.getenv_opt "CLOUDFLARE_API_TOKEN_FILE")
  in
  String.trim (In_channel.with_open_bin file In_channel.input_all)
