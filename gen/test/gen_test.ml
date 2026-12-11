(* Decode, then encode back, with the module generated from spec.json. *)
module M = Gen_test_m.M

let roundtrip name codec s =
  match Cloudflare_runtime.decode_json codec s with
  | Error e -> Printf.printf "%s: decode error: %s\n" name e
  | Ok v -> (
      match Jsont_bytesrw.encode_string codec v with
      | Ok s' -> Printf.printf "%s: %s\n" name s'
      | Error e -> Printf.printf "%s: encode error: %s\n" name e)

let encode name codec v =
  match Jsont_bytesrw.encode_string codec v with
  | Ok s -> Printf.printf "%s: %s\n" name s
  | Error e -> Printf.printf "%s: encode error: %s\n" name e

let () =
  (* The shared case keeps its members, also inside the second union. *)
  roundtrip "shared case" M.U1.jsont
    {|{"type":"shared","x":"1","back":{"type":"shared","x":"2","back":{"type":"two","z":3}}}|};
  roundtrip "other case" M.U1.jsont {|{"type":"one","y":"a"}|};
  roundtrip "tree" M.Tree.jsont
    {|{"label":"root","children":[{"label":"a"}],"named":{"b":{"children":[]}}}|};
  roundtrip "ping-pong" M.Ping.jsont {|{"n":1,"pong":{"m":2,"ping":{"n":3}}}|};
  (* make: the server-set id is not sent; null is sent apart from absent. *)
  encode "thing" M.Thing.jsont (M.Thing.make ~name:"a" ());
  encode "thing, null note" M.Thing.jsont
    { (M.Thing.make ~name:"a" ~maybe:"m" ()) with note = Some None };
  encode "thing, note" M.Thing.jsont (M.Thing.make ~name:"a" ~note:"n" ())
