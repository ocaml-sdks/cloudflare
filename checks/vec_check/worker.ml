(* The generated Vectorize binding against a real index (run.sh).
   /upsert    three vectors, with metadata, in namespace "docs"
   /describe  the index's information
   /query     similarity queries, filtered, by id, and get_by_ids
   /delete    delete the three vectors *)
open Lwt.Syntax
module W = Cloudflare_worker
module V = Cloudflare_worker_bindings.Vectorize

let json s = Result.get_ok (Jsont_bytesrw.decode_string Jsont.json s)
let show j = Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j)

(* 32 dimensions: a basis vector, slightly perturbed. *)
let vec ?(eps = 0.) i =
  List.init 32 (fun j -> if j = i then 1. else if j = i + 1 then eps else 0.)

let vectors : V.Vector.t list =
  let md lang =
    Some
      (Cloudflare_runtime.String_map.of_list
         [ ("lang", json (Printf.sprintf "%S" lang)) ])
  in
  [
    { id = "a"; values = vec 0; namespace = Some "docs"; metadata = md "ocaml" };
    {
      id = "b";
      values = vec ~eps:0.5 0;
      namespace = Some "docs";
      metadata = md "js";
    };
    { id = "c"; values = vec 5; namespace = Some "docs"; metadata = md "ocaml" };
  ]

let show_matches (m : V.Matches.t) =
  String.concat ", "
    (List.map
       (fun (x : V.Match.t) ->
         Printf.sprintf "%s %.3f%s%s" x.id x.score
           (match x.metadata with
           | Some md ->
               " "
               ^ String.concat ","
                   (List.map
                      (fun (k, v) -> k ^ "=" ^ show v)
                      (Cloudflare_runtime.String_map.bindings md))
           | None -> "")
           (match x.values with
           | Some l -> Printf.sprintf " (%d values)" (List.length l)
           | None -> ""))
       m.matches)

let fetch req env _ctx =
  let v = Env.vec env in
  Lwt.catch
    (fun () ->
      match W.Request.path req with
      | "/upsert" ->
          let+ r = V.upsert v vectors in
          W.Response.text (Printf.sprintf "upsert: mutation %s\n" r.mutation_id)
      | "/describe" ->
          let+ i = V.describe v in
          W.Response.text
            (Printf.sprintf
               "%.0f vectors, %.0f dimensions, processed up to %s (mutation %s)\n"
               i.vector_count i.dimensions i.processed_up_to_datetime
               i.processed_up_to_mutation)
      | "/query" ->
          let options : V.Query_options.t =
            {
              top_k = Some 3.;
              namespace = Some "docs";
              return_values = Some true;
              return_metadata = Some (Metadata_retrieval_level All);
              filter = None;
            }
          in
          let* all = V.query ~options v (vec 0) in
          let* ocaml =
            V.query v (vec 0)
              ~options:
                {
                  options with
                  return_values = None;
                  filter =
                    Some
                      (Cloudflare_runtime.String_map.singleton "lang"
                         (json {|"ocaml"|}));
                }
          in
          let* by_id =
            V.query_by_id v "c"
              ~options:
                { options with return_values = None; return_metadata = None }
          in
          let+ got = V.get_by_ids v [ "a"; "c"; "missing" ] in
          W.Response.text
            (Printf.sprintf
               "query near a: %s\n\
                filtered on lang=ocaml: %s\n\
                query_by_id c: %s\n\
                get_by_ids a,c,missing: %s\n"
               (show_matches all) (show_matches ocaml) (show_matches by_id)
               (String.concat ", "
                  (List.map
                     (fun (x : V.Vector.t) ->
                       Printf.sprintf "%s (%d values, first %.1f, namespace %s)"
                         x.id (List.length x.values) (List.hd x.values)
                         (Option.value x.namespace ~default:"-"))
                     got)))
      | "/delete" ->
          let+ r = V.delete_by_ids v [ "a"; "b"; "c" ] in
          W.Response.text (Printf.sprintf "delete: mutation %s\n" r.mutation_id)
      | _ -> Lwt.return (W.Response.text ~status:404 "not found\n"))
    (function
      | Cloudflare_lwt.Error (Runtime m) ->
          Lwt.return (W.Response.text ~status:500 ("error: " ^ m ^ "\n"))
      | e -> Lwt.fail e)

let () = W.run ~fetch ()
