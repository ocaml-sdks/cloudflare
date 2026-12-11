(* One Workers AI scenario, through any implementation of
   Cloudflare_ai.S, for any I/O library. Small, cheap models and short
   outputs. *)

module Make (A : Cloudflare_ai.S) = struct
  let ( let* ) = A.Io.bind
  let line buf fmt = Printf.kbprintf (fun b -> Buffer.add_char b '\n') buf fmt

  let llm =
    Cloudflare_ai.Text_generation.model "@cf/ibm-granite/granite-4.0-h-micro"

  let embed = Cloudflare_ai.Embeddings.model "@cf/baai/bge-small-en-v1.5"

  let run ai =
    let buf = Buffer.create 512 in
    let* o =
      A.run ai llm
        (Cloudflare_ai.Text_generation.input ~max_tokens:16 ~seed:42
           [
             { role = "system"; content = "Answer with one word." };
             { role = "user"; content = "What is the capital of France?" };
           ])
    in
    line buf "text generation: %S (%s)" (String.trim o.response)
      (match o.usage with
      | Some u -> Printf.sprintf "%.0f tokens" u.total_tokens
      | None -> "no usage");
    let* e = A.run ai embed [ "OCaml"; "Cloudflare Workers" ] in
    line buf "embeddings: shape [%s], %d vectors of %d floats"
      (String.concat "," (List.map string_of_int e.shape))
      (List.length e.data)
      (match e.data with v :: _ -> List.length v | [] -> 0);
    let* j =
      A.run_json ai "@cf/huggingface/distilbert-sst-2-int8"
        (Result.get_ok
           (Jsont_bytesrw.decode_string Jsont.json {|{"text":"I love OCaml"}|}))
    in
    line buf "run_json (sentiment): %s"
      (Result.get_ok (Jsont_bytesrw.encode_string Jsont.json j));
    let* err =
      A.Io.catch
        (fun () ->
          A.Io.map
            (fun _ -> "no error")
            (A.run_json ai "@cf/no/such-model" (Jsont.Json.object' [])))
        (function
          | Cloudflare_runtime.Error e ->
              A.Io.return (Format.asprintf "%a" Cloudflare_runtime.pp_error e)
          | e -> A.Io.return (Printexc.to_string e))
    in
    line buf "unknown model: %s" err;
    A.Io.return (Buffer.contents buf)
end
