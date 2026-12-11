(* Recursive types (a type that refers to itself, and mutually recursive
   ones), and arrays declared through allOf: decoding, then encoding back. *)

let roundtrip name codec s f =
  match Jsont_bytesrw.decode_string codec s with
  | Error e ->
      Printf.printf "%s: decode error: %s\n" name
        (List.hd (String.split_on_char '\n' e))
  | Ok v -> (
      Printf.printf "%s: %s\n" name (f v);
      match Jsont_bytesrw.encode_string codec v with
      | Ok s' -> Printf.printf "  re-encoded: %s\n" s'
      | Error e -> Printf.printf "  encode error: %s\n" e)

(* Mutually recursive: a filter node is a group of nodes, or a leaf. *)
module T = Cloudflare_api_observability.Telemetry

let rec filter (n : T.Filter_node.t) =
  match n.kind with
  | Group g -> "(" ^ String.concat " " (List.map filter g.filters) ^ ")"
  | Filter l -> l.key
  | Other _ -> "?"

(* Recursive: a trace step has sub-steps. *)
module Tr = Cloudflare_api_request_tracers.Traces

let rec trace (t : Tr.Trace_item.t) =
  Option.value ~default:"-" t.step_name
  ^
  match t.trace with
  | None | Some [] -> ""
  | Some l -> "[" ^ String.concat "," (List.map trace l) ^ "]"

(* An array through allOf: a Worker's bindings, a tagged union. *)
module S =
  Cloudflare_api_workers_for_platforms.Dispatch_namespaces.Scripts.Settings

let binding (b : S.Binding_item.t) =
  match b.type_ with
  | Kv_namespace k -> "kv " ^ k.name ^ "=" ^ k.namespace_id
  | Plain_text p -> "text " ^ p.name
  | Other _ -> "other"
  | _ -> "some other known kind"

let () =
  roundtrip "filter" T.Filter_node.jsont
    {|{"kind":"group","filterCombination":"and","filters":[
        {"kind":"filter","key":"$metadata.service","operation":"eq","type":"string","value":"api"},
        {"kind":"group","filterCombination":"or","filters":[
          {"kind":"filter","key":"a","operation":"exists","type":"string"},
          {"kind":"filter","key":"b","operation":"exists","type":"string"}]}]}|}
    filter;
  roundtrip "trace" Tr.Trace_item.jsont
    {|{"step_name":"root","trace":[{"step_name":"a"},{"step_name":"b","trace":[{"step_name":"c"}]}]}|}
    trace;
  roundtrip "bindings" S.Namespace_script_and_version_settings_item.jsont
    {|{"bindings":[{"type":"kv_namespace","name":"KV","namespace_id":"0123"},
                   {"type":"plain_text","name":"GREETING","text":"hi"},
                   {"type":"future_kind","name":"X"}]}|}
    (fun s ->
      String.concat "; "
        (List.map binding (Option.value ~default:[] s.bindings)))
