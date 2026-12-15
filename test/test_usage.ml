(* How the generated API reads in practice: requests a user would build,
   with record literals, then with the [make] constructors (the same
   requests), printed (no network). *)
module R = Cloudflare_runtime

let auth = R.Token "t"

let show name op =
  let r = R.to_http ~auth op in
  Printf.printf "%s: %s %s\n" name r.meth r.url;
  let boundary = Str.regexp "ocaml-openapi-[0-9a-f]+" in
  Option.iter
    (fun b -> Printf.printf "  %s\n" (Str.global_replace boundary "BOUNDARY" b))
    r.body

module Dns = Cloudflare_api_dns.Records

let () =
  (* Create an A record *)
  show "dns create"
    (Dns.create ~zone_id:"z"
       ~body:
         {
           comment = None;
           name = Some "www.example.com";
           proxied = Some true;
           tags = None;
           ttl = Some 300.;
           type_ =
             A
               {
                 settings = None;
                 content = Some "192.0.2.1";
                 private_routing = None;
               };
         }
       ());
  (* Change its TTL *)
  show "dns edit ttl"
    (Dns.edit ~zone_id:"z" ~dns_record_id:"r"
       ~body:
         {
           comment = None;
           name = None;
           proxied = None;
           tags = None;
           ttl = Some 60.;
           type_ = A { settings = None; content = None; private_routing = None };
         }
       ())

let () =
  show "dns clear comment"
    (Dns.edit ~zone_id:"z" ~dns_record_id:"r"
       ~body:
         {
           comment = Some None;
           name = None;
           proxied = None;
           tags = None;
           ttl = None;
           type_ = A { settings = None; content = None; private_routing = None };
         }
       ())

module Settings = Cloudflare_api_zones.Settings

let () =
  show "zone setting"
    (Settings.edit ~zone_id:"z" ~setting_id:"always_online"
       ~body:(With_value { value = Some (Always_online_value On) })
       ())

module Ws = Cloudflare_api_workers.Legacy.Scripts.Script_and_version_settings

let () =
  show "worker settings"
    (Ws.edit ~account_id:"a" ~script_name:"s"
       ~body:
         {
           settings =
             Some
               {
                 annotations = None;
                 bindings =
                   Some
                     [
                       {
                         type_ =
                           Kv_namespace { name = "KV"; namespace_id = "ns" };
                       };
                       { type_ = Plain_text { name = "GREETING"; text = "hi" } };
                     ];
                 cache_options = None;
                 compatibility_date = None;
                 compatibility_flags = None;
                 exports = None;
                 exports_reconciliation = None;
                 limits = None;
                 logpush = None;
                 migrations = None;
                 observability = None;
                 placement = None;
                 tags = None;
                 tail_consumers = None;
                 usage_model = None;
               };
         }
       ())

module Cors = Cloudflare_api_r2.Buckets.Cors

let () =
  show "r2 cors"
    (Cors.replace ~account_id:"a" ~bucket_name:"b"
       ~body:
         {
           rules =
             Some
               [
                 {
                   allowed =
                     {
                       headers = None;
                       methods = [ GET; HEAD ];
                       origins = [ "*" ];
                     };
                   expose_headers = None;
                   id = None;
                   max_age_seconds = Some 3600.;
                 };
               ];
         }
       ())

(* The same requests, with the constructors. *)
let () =
  print_endline "-- with make";
  show "dns create"
    (Dns.create ~zone_id:"z"
       ~body:
         (Dns.Dns_record_post.make ~name:"www.example.com" ~proxied:true
            ~ttl:300.
            ~type_:(A (Dns.A_record.make ~content:"192.0.2.1" ()))
            ())
       ());
  show "dns edit ttl"
    (Dns.edit ~zone_id:"z" ~dns_record_id:"r"
       ~body:
         (Dns.Dns_record_patch.make ~ttl:60.
            ~type_:(A (Dns.A_record.make ()))
            ())
       ());
  (* Clear its comment: null, not left out *)
  show "dns clear comment"
    (Dns.edit ~zone_id:"z" ~dns_record_id:"r"
       ~body:
         {
           (Dns.Dns_record_patch.make ~type_:(A (Dns.A_record.make ())) ()) with
           comment = Some None;
         }
       ());
  show "zone setting"
    (Settings.edit ~zone_id:"z" ~setting_id:"always_online"
       ~body:
         (With_value
            (Settings.Zone_settings_single_request_with_value.make
               ~value:(Always_online_value On) ()))
       ());
  show "worker settings"
    (Ws.edit ~account_id:"a" ~script_name:"s"
       ~body:
         (Ws.Edit_body.make
            ~settings:
              (Ws.Script_and_version_settings_item.make
                 ~bindings:
                   [
                     Ws.Binding_item.make
                       ~type_:
                         (Kv_namespace
                            (Ws.Binding_kind_kv_namespace.make ~name:"KV"
                               ~namespace_id:"ns" ()))
                       ();
                     Ws.Binding_item.make
                       ~type_:
                         (Plain_text
                            (Ws.Binding_kind_plain_text.make ~name:"GREETING"
                               ~text:"hi" ()))
                       ();
                   ]
                 ())
            ())
       ());
  show "r2 cors"
    (Cors.replace ~account_id:"a" ~bucket_name:"b"
       ~body:
         (Cors.Replace_body.make
            ~rules:
              [
                Cors.Cors_rule.make
                  ~allowed:
                    (Cors.Cors_rule_allowed.make ~methods:[ GET; HEAD ]
                       ~origins:[ "*" ] ())
                  ~max_age_seconds:3600. ();
              ]
            ())
       ())

(* A type both sent and received: an optional member that may be null is
   absent (None), null (Some None) or a value, and is sent back as read. *)
let () =
  print_endline "-- null kept apart from absent";
  let module O = Ws.Observability_2 in
  List.iter
    (fun s ->
      match Jsont_bytesrw.decode_string O.jsont s with
      | Error e -> print_endline ("decode error: " ^ e)
      | Ok (o : O.t) ->
          let rate =
            match o.head_sampling_rate with
            | None -> "None"
            | Some None -> "Some None"
            | Some (Some r) -> Printf.sprintf "Some (Some %g)" r
          in
          Printf.printf "%-45s head_sampling_rate = %-15s back: %s\n" s rate
            (Result.get_ok (Jsont_bytesrw.encode_string O.jsont o)))
    [
      {|{"enabled":true}|};
      {|{"enabled":true,"head_sampling_rate":null}|};
      {|{"enabled":true,"head_sampling_rate":0.5}|};
    ]

(* Members the server sets ([id], [last_updated] of a snippet rule) are
   optional in [make] and not sent while they hold the default. *)
module Snippets = Cloudflare_api_snippets.Rules

let () =
  print_endline "-- server-set members left out";
  show "snippet rules"
    (Snippets.update ~zone_id:"z"
       ~body:
         (Snippets.Update_body.make
            ~rules:
              [
                Snippets.Snippet_rules_item.make ~expression:"true"
                  ~snippet_name:"s" ();
              ]
            ())
       ())
