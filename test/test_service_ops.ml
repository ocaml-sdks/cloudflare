(* The requests of the operations the services expose (their [*_op]s), as
   the services send them (no network). *)

module R = Cloudflare_runtime
module S = Cloudflare_services_lwt

let auth = R.Token "TOKEN"
let client = Cloudflare_lwt.Client.make auth

let normalize_boundary ct body =
  let prefix = "multipart/form-data; boundary=" in
  if String.starts_with ~prefix ct then
    let b = String.sub ct (String.length prefix) (String.length ct - String.length prefix) in
    let ph = "ocaml-cloudflare-00000000000000000000000000000000" in
    let replace s =
      let n = String.length b and m = String.length s in
      let buf = Buffer.create m in
      let rec loop i =
        if i + n <= m && String.sub s i n = b then (
          Buffer.add_string buf ph;
          loop (i + n))
        else if i < m then (
          Buffer.add_char buf s.[i];
          loop (i + 1))
      in
      loop 0;
      Buffer.contents buf
    in
    (replace ct, Option.map replace body)
  else (ct, body)

let show name op =
  let r = R.to_http ~auth op in
  let ct, body =
    match List.assoc_opt "Content-Type" r.headers with
    | Some c ->
        let c, b = normalize_boundary c r.body in
        (" [" ^ c ^ "]", b)
    | None -> ("", r.body)
  in
  Printf.printf "%s: %s %s%s\n" name r.meth r.url ct;
  Option.iter (fun b -> Printf.printf "  %s\n" (String.concat "\n  " (String.split_on_char '\n' b))) body

let () =
  let kv = S.Kv.v ~account_id:"acc" ~namespace_id:"ns" client in
  Printf.printf "Kv: %s %s\n" (S.Kv.account_id kv) (S.Kv.namespace_id kv);
  show "Kv.get_op" (S.Kv.get_op kv "a/b c");
  show "Kv.metadata_op" (S.Kv.metadata_op kv "k");
  show "Kv.put_op" (S.Kv.put_op ~expiration_ttl:60 kv "k" "value");
  show "Kv.put_op ~metadata" (S.Kv.put_op ~metadata:(Jsont.Json.object' []) kv "k" "value");
  show "Kv.delete_op" (S.Kv.delete_op kv "k");
  show "Kv.list_op" (S.Kv.list_op ~prefix:"p/" ~limit:10 ~cursor:"c" kv);
  let r2 = S.R2.v ~account_id:"acc" ~bucket:"b" client in
  Printf.printf "R2: %s %s\n" (S.R2.account_id r2) (S.R2.bucket r2);
  show "R2.get_op" (S.R2.get_op r2 "dir/x.txt");
  show "R2.put_op" (S.R2.put_op r2 "x");
  show "R2.delete_op" (S.R2.delete_op r2 "x");
  let d1 = S.D1.v ~account_id:"acc" ~database_id:"db" client in
  Printf.printf "D1: %s %s\n" (S.D1.account_id d1) (S.D1.database_id d1);
  show "D1.query_op" (S.D1.query_op ~params:[ Int 1; Text "a"; Null ] d1 Jsont.json "SELECT ?, ?, ?");
  show "D1.batch_op" (S.D1.batch_op d1 [ ("INSERT INTO t VALUES (?)", [ Bool true ]); ("DELETE FROM t", []) ]);
  let q = S.Queues.v ~account_id:"acc" ~queue_id:"q" client in
  Printf.printf "Queues: %s %s\n" (S.Queues.account_id q) (S.Queues.queue_id q);
  show "Queues.send_op" (S.Queues.send_op ~delay_seconds:5 q (`Text "hello"));
  show "Queues.send_batch_op" (S.Queues.send_batch_op q [ `Text "a"; `Json (Jsont.Json.number 1.) ]);
  show "Queues.pull_op" (S.Queues.pull_op ~batch_size:10 q);
  let ai = S.Ai.v ~account_id:"acc" client in
  Printf.printf "Ai: %s\n" (S.Ai.account_id ai);
  show "Ai.json_op" (S.Ai.json_op ai "@cf/meta/llama-3.1-8b-instruct" (Jsont.Json.object' []));
  show "Ai.text_op" (S.Ai.text_op ai "@cf/myshell-ai/melotts" (Jsont.Json.object' []))

(* The example of doc/services.md ("Dropping down to the generated layer"),
   type-checked. *)
let _example kv key =
  let op = { (S.Kv.get_op kv key) with response = Cloudflare_runtime.Raw } in
  Cloudflare_lwt.Client.run ~retry:Cloudflare_lwt.no_retry (S.Kv.client kv) op
