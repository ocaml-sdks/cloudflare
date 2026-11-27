(* Untagged unions: generated ones, and the ranking rules on synthetic
   alternatives. *)

let show codec s =
  match Jsont_bytesrw.decode_string codec s with
  | Ok v -> (match Jsont_bytesrw.encode_string codec v with Ok s -> s | Error e -> "encode error: " ^ e)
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
  | Zone_settings_single_request_1 _ -> "request_1 {enabled}"
  | Zone_settings_single_request_2 _ -> "request_2 {value}"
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
      (U.decode ~other:(fun j -> Other j)
         [ U.case (U.Object ([ "a"; "b" ], [ "a" ])) a_jsont (fun (a, b) -> A (a, b));
           U.case (U.Object ([ "a"; "c" ], [ "a"; "c" ])) b_jsont (fun (a, c) -> B (a, c)) ])
    ~enc:(function A (a, b) -> U.encode a_jsont (a, b) | B (a, c) -> U.encode b_jsont (a, c) | Other j -> j)
    Jsont.json

let ab_name = function A _ -> "A" | B _ -> "B" | Other _ -> "Other"

let decode codec name s =
  match Jsont_bytesrw.decode_string codec s with Ok v -> name v | Error e -> "error: " ^ List.hd (String.split_on_char '\n' e)

let () =
  print_endline "== generated: TLS setting value (array | enum | enum)";
  List.iter
    (fun s -> Printf.printf "  %-26s -> %-22s round trip %s\n" s (decode Tls.Value.jsont tls_name s) (show Tls.Value.jsont s))
    [ {|["ECDHE-RSA-AES128-GCM"]|}; {|"1.2"|}; {|"on"|}; {|"maybe"|}; {|42|} ];
  print_endline "== generated: zone setting request ({enabled} | {value})";
  List.iter
    (fun s -> Printf.printf "  %-26s -> %s\n" s (decode Settings.Zone_settings_single_request.jsont request_name s))
    [ {|{"enabled": true}|}; {|{"value": "on"}|}; {|{}|} ];
  print_endline "== ranking: A {a; b?} | B {a; c}";
  List.iter
    (fun s -> Printf.printf "  %-26s -> %-6s round trip %s\n" s (decode ab_jsont ab_name s) (show ab_jsont s))
    [ {|{"a": 1}|}; {|{"a": 1, "b": 2}|}; {|{"a": 1, "c": 3}|}; {|{"c": 3, "a": 1, "b": 2}|}; {|{"x": 1}|}; {|"str"|} ]
