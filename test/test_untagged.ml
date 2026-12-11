(* Untagged unions: generated ones, and the ranking rules on synthetic
   alternatives. *)

let show codec s =
  match Jsont_bytesrw.decode_string codec s with
  | Ok v -> (
      match Jsont_bytesrw.encode_string codec v with
      | Ok s -> s
      | Error e -> "encode error: " ^ e)
  | Error e -> "decode error: " ^ List.hd (String.split_on_char '\n' e)

module Tls = Cloudflare_api_zones.Hostnames.Settings.Tls

let tls_name (v : Tls.Value.t) =
  match v with
  | List l -> Printf.sprintf "List [%s]" (String.concat "; " l)
  | Value_2 x -> "Value_2 " ^ Tls.Value_2.to_string x
  | Value_3 x -> "Value_3 " ^ Tls.Value_3.to_string x
  | Other _ -> "Other"

module Settings = Cloudflare_api_zones.Settings

let request_name (v : Settings.Zone_settings_single_request.t) =
  match v with
  | With_enabled _ -> "with_enabled {enabled}"
  | With_value _ -> "with_value {value}"
  | Other _ -> "Other"

(* Synthetic: A {a; b?}, B {a; c}, both strict. *)
type ab = A of int * int option | B of int * int | Other of Jsont.json

let a_jsont =
  Jsont.Object.map (fun a b -> (a, b))
  |> Jsont.Object.mem "a" Jsont.int ~enc:fst
  |> Jsont.Object.opt_mem "b" Jsont.int ~enc:snd
  |> Jsont.Object.finish

let b_jsont =
  Jsont.Object.map (fun a c -> (a, c))
  |> Jsont.Object.mem "a" Jsont.int ~enc:fst
  |> Jsont.Object.mem "c" Jsont.int ~enc:snd
  |> Jsont.Object.finish

let ab_jsont =
  let module U = Cloudflare_runtime.Untagged in
  Jsont.map
    ~dec:
      (U.decode
         ~other:(fun j -> Other j)
         [
           U.case
             (U.Object ([ "a"; "b" ], [ "a" ]))
             a_jsont
             (fun (a, b) -> A (a, b));
           U.case
             (U.Object ([ "a"; "c" ], [ "a"; "c" ]))
             b_jsont
             (fun (a, c) -> B (a, c));
         ])
    ~enc:(function
      | A (a, b) -> U.encode a_jsont (a, b)
      | B (a, c) -> U.encode b_jsont (a, c)
      | Other j -> j)
    Jsont.json

let ab_name = function A _ -> "A" | B _ -> "B" | Other _ -> "Other"

let decode codec name s =
  match Jsont_bytesrw.decode_string codec s with
  | Ok v -> name v
  | Error e -> "error: " ^ List.hd (String.split_on_char '\n' e)

let () =
  print_endline "== generated: TLS setting value (array | enum | enum)";
  List.iter
    (fun s ->
      Printf.printf "  %-26s -> %-22s round trip %s\n" s
        (decode Tls.Value.jsont tls_name s)
        (show Tls.Value.jsont s))
    [ {|["ECDHE-RSA-AES128-GCM"]|}; {|"1.2"|}; {|"on"|}; {|"maybe"|}; {|42|} ];
  print_endline "== generated: zone setting request ({enabled} | {value})";
  List.iter
    (fun s ->
      Printf.printf "  %-26s -> %s\n" s
        (decode Settings.Zone_settings_single_request.jsont request_name s))
    [ {|{"enabled": true}|}; {|{"value": "on"}|}; {|{}|} ];
  print_endline "== ranking: A {a; b?} | B {a; c}";
  List.iter
    (fun s ->
      Printf.printf "  %-26s -> %-6s round trip %s\n" s
        (decode ab_jsont ab_name s)
        (show ab_jsont s))
    [
      {|{"a": 1}|};
      {|{"a": 1, "b": 2}|};
      {|{"a": 1, "c": 3}|};
      {|{"c": 3, "a": 1, "b": 2}|};
      {|{"x": 1}|};
      {|"str"|};
    ]

(* Nested tagged unions, written the way the generator writes them: the tag
   stack must give each Other its own tag. Outer: tag "kind", case "box"
   holds an inner union (tag "type", case "leaf"). *)
type inner_case = Leaf of int | Inner_other of Jsont.json
type inner = { itype : inner_case }
type outer_case = Box of inner | Outer_other of Jsont.json
type outer = { kind : outer_case }

let inner_jsont =
  let tagged = Cloudflare_runtime.Tagged.create ~name:"type" in
  let norm s = if s = "leaf" then s else "" in
  let leaf =
    Jsont.Object.Case.map "leaf"
      (Jsont.Object.map Fun.id
      |> Jsont.Object.mem "v" Jsont.int ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun v ->
        Cloudflare_runtime.Tagged.known tagged;
        Leaf v)
  in
  let other =
    Jsont.Object.Case.map ""
      (Jsont.Object.map Fun.id
      |> Jsont.Object.keep_unknown Jsont.json_mems ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun j -> Inner_other (Cloudflare_runtime.Tagged.other tagged j))
  in
  Jsont.Object.map (fun itype -> { itype })
  |> Jsont.Object.case_mem "type"
       (Cloudflare_runtime.Tagged.tag_jsont tagged)
       ~tag_compare:(fun a b -> compare (norm a) (norm b))
       ~enc:(fun r -> r.itype)
       ~enc_case:(function
         | Leaf v -> Jsont.Object.Case.value leaf v
         | Inner_other j ->
             Jsont.Object.Case.value other
               (Cloudflare_runtime.Tagged.encode_other tagged j))
       Jsont.Object.Case.[ make leaf; make other ]
  |> Jsont.Object.finish

let outer_jsont =
  let tagged = Cloudflare_runtime.Tagged.create ~name:"kind" in
  let norm s = if s = "box" then s else "" in
  let box =
    Jsont.Object.Case.map "box"
      (Jsont.Object.map Fun.id
      |> Jsont.Object.mem "inner" inner_jsont ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun i ->
        Cloudflare_runtime.Tagged.known tagged;
        Box i)
  in
  let other =
    Jsont.Object.Case.map ""
      (Jsont.Object.map Fun.id
      |> Jsont.Object.keep_unknown Jsont.json_mems ~enc:Fun.id
      |> Jsont.Object.finish)
      ~dec:(fun j -> Outer_other (Cloudflare_runtime.Tagged.other tagged j))
  in
  Jsont.Object.map (fun kind -> { kind })
  |> Jsont.Object.case_mem "kind"
       (Cloudflare_runtime.Tagged.tag_jsont tagged)
       ~tag_compare:(fun a b -> compare (norm a) (norm b))
       ~enc:(fun r -> r.kind)
       ~enc_case:(function
         | Box i -> Jsont.Object.Case.value box i
         | Outer_other j ->
             Jsont.Object.Case.value other
               (Cloudflare_runtime.Tagged.encode_other tagged j))
       Jsont.Object.Case.[ make box; make other ]
  |> Jsont.Object.finish

let () =
  print_endline "== nested tagged unions: decode, encode back";
  List.iter
    (fun s -> Printf.printf "  %-58s -> %s\n" s (show outer_jsont s))
    [
      {|{"kind":"box","inner":{"type":"leaf","v":1}}|};
      {|{"kind":"box","inner":{"type":"twig","w":2}}|};
      {|{"inner":{"w":2,"type":"twig"},"kind":"box"}|};
      {|{"kind":"crate","inner":{"type":"twig","w":2}}|};
    ]

let () =
  print_endline "== list of nested unions";
  let l = Jsont.list outer_jsont in
  print_endline
    ("  "
    ^ show l
        {|[{"kind":"crate","x":1},{"kind":"box","inner":{"type":"twig"}},{"kind":"bag"}]|}
    )
