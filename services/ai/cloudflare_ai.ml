module Model = struct
  type ('a, 'b) t = { name : string; input : 'a Jsont.t; output : 'b Jsont.t }

  let v name input output = { name; input; output }
  let name m = m.name
  let input m = m.input
  let output m = m.output
end

let opt_mem name codec ~enc o =
  Jsont.Object.mem name (Jsont.option codec) ~dec_absent:None ~enc_omit:Option.is_none ~enc o

module Text_generation = struct
  type message = { role : string; content : string }
  type input = { messages : message list; max_tokens : int option; temperature : float option; seed : int option }

  let input ?max_tokens ?temperature ?seed messages = { messages; max_tokens; temperature; seed }

  type usage = { prompt_tokens : float; completion_tokens : float; total_tokens : float }
  type output = { response : string; usage : usage option }

  let message_jsont =
    Jsont.Object.map ~kind:"message" (fun role content -> { role; content })
    |> Jsont.Object.mem "role" Jsont.string ~enc:(fun m -> m.role)
    |> Jsont.Object.mem "content" Jsont.string ~enc:(fun m -> m.content)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let input_jsont =
    Jsont.Object.map ~kind:"text generation input" (fun messages max_tokens temperature seed ->
        { messages; max_tokens; temperature; seed })
    |> Jsont.Object.mem "messages" (Jsont.list message_jsont) ~enc:(fun i -> i.messages)
    |> opt_mem "max_tokens" Jsont.int ~enc:(fun i -> i.max_tokens)
    |> opt_mem "temperature" Jsont.number ~enc:(fun i -> i.temperature)
    |> opt_mem "seed" Jsont.int ~enc:(fun i -> i.seed)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let num name ~enc o = Jsont.Object.mem name (Cloudflare_runtime.lenient 0. Jsont.number) ~dec_absent:0. ~enc o

  let usage_jsont =
    Jsont.Object.map ~kind:"usage" (fun prompt_tokens completion_tokens total_tokens ->
        { prompt_tokens; completion_tokens; total_tokens })
    |> num "prompt_tokens" ~enc:(fun u -> u.prompt_tokens)
    |> num "completion_tokens" ~enc:(fun u -> u.completion_tokens)
    |> num "total_tokens" ~enc:(fun u -> u.total_tokens)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  (* Two shapes: {"response": ...} (older models; null for an empty
     response), and OpenAI's chat completions, {"choices": [{"message":
     {"content": ...}}]} (newer ones). Encoded as the former. *)
  let content_jsont =
    Jsont.Object.map ~kind:"message" Fun.id
    |> opt_mem "content" Jsont.string ~enc:Fun.id
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let choice_jsont =
    Jsont.Object.map ~kind:"choice" Option.join
    |> opt_mem "message" content_jsont ~enc:(fun c -> Some c)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let output_jsont =
    Jsont.Object.map ~kind:"text generation output" (fun response choices usage ->
        let response =
          match (response, choices) with
          | Some r, _ -> r
          | None, Some c :: _ -> c
          | None, _ -> ""
        in
        { response; usage })
    |> opt_mem "response" Jsont.string ~enc:(fun o -> Some o.response)
    |> Jsont.Object.mem "choices" (Cloudflare_runtime.lenient [] (Jsont.list choice_jsont)) ~dec_absent:[]
         ~enc_omit:(fun _ -> true) ~enc:(fun _ -> [])
    |> opt_mem "usage" usage_jsont ~enc:(fun o -> o.usage)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let model name = Model.v name input_jsont output_jsont
end

module Embeddings = struct
  type output = { shape : int list; data : float list list }

  let input_jsont =
    Jsont.Object.map ~kind:"embeddings input" Fun.id
    |> Jsont.Object.mem "text" (Jsont.list Jsont.string) ~enc:Fun.id
    |> Jsont.Object.finish

  let output_jsont =
    Jsont.Object.map ~kind:"embeddings output" (fun shape data -> { shape; data })
    |> Jsont.Object.mem "shape" (Cloudflare_runtime.lenient [] (Jsont.list Jsont.int)) ~dec_absent:[]
         ~enc:(fun o -> o.shape)
    |> Jsont.Object.mem "data" (Cloudflare_runtime.lenient [] (Jsont.list (Jsont.list Jsont.number))) ~dec_absent:[]
         ~enc:(fun o -> o.data)
    |> Jsont.Object.skip_unknown |> Jsont.Object.finish

  let model name = Model.v name input_jsont output_jsont
end

module Text_stream = struct
  let input i =
    match Jsont.Json.encode Text_generation.input_jsont i with
    | Ok (Jsont.Object (mems, meta)) ->
        Jsont.Object (mems @ [ Jsont.Json.mem (Jsont.Json.name "stream") (Jsont.Json.bool true) ], meta)
    | Ok j -> j
    | Error e -> invalid_arg e

  type parser = {
    line : Buffer.t;
    mutable data : string list;
    mutable pending_cr : bool;
    mutable done_ : bool;
  }

  let parser () = { line = Buffer.create 256; data = []; pending_cr = false; done_ = false }

  let mem k = function
    | Jsont.Object (mems, _) -> List.find_map (fun ((n, _), v) -> if n = k then Some v else None) mems
    | _ -> None

  let string = function Some (Jsont.String (s, _)) -> Some s | _ -> None

  (* The text of one event's data. *)
  let text data =
    match Jsont_bytesrw.decode_string Jsont.json data with
    | Error _ -> None
    | Ok j -> (
        match string (mem "response" j) with
        | Some s -> Some s
        | None -> (
            match mem "choices" j with
            | Some (Jsont.Array (c :: _, _)) -> string (Option.bind (mem "delta" c) (mem "content"))
            | _ -> None))

  let flush_event p out =
    match p.data with
    | [] -> out
    | lines ->
        p.data <- [];
        let payload = String.concat "\n" (List.rev lines) in
        if payload = "[DONE]" then (
          p.done_ <- true;
          out)
        else match text payload with Some s -> s :: out | None -> out

  let handle_line p line out =
    if p.done_ then out
    else if line = "" then flush_event p out
    else (
      if String.length line >= 5 && String.sub line 0 5 = "data:" then (
        let start = if String.length line > 5 && line.[5] = ' ' then 6 else 5 in
        p.data <- String.sub line start (String.length line - start) :: p.data);
      out)

  (* Incremental O(N) SSE line/event scanner handling LF, CRLF and CR. *)
  let feed p bytes =
    if p.done_ then []
    else
      let len = String.length bytes in
      let rec scan i seg_start out =
        if p.done_ then out
        else if i >= len then (
          if i > seg_start then Buffer.add_substring p.line bytes seg_start (i - seg_start);
          out)
        else
          match bytes.[i] with
          | '\n' ->
              if i > seg_start then Buffer.add_substring p.line bytes seg_start (i - seg_start);
              let line = Buffer.contents p.line in
              Buffer.clear p.line;
              let out = handle_line p line out in
              scan (i + 1) (i + 1) out
          | '\r' ->
              if i > seg_start then Buffer.add_substring p.line bytes seg_start (i - seg_start);
              let line = Buffer.contents p.line in
              Buffer.clear p.line;
              let out = handle_line p line out in
              if i + 1 < len then
                let next = if bytes.[i + 1] = '\n' then i + 2 else i + 1 in
                scan next next out
              else (
                p.pending_cr <- true;
                out)
          | _ -> scan (i + 1) seg_start out
      in
      let start =
        if p.pending_cr then (
          p.pending_cr <- false;
          if len > 0 && bytes.[0] = '\n' then 1 else 0)
        else 0
      in
      List.rev (scan start start [])

  let finish p =
    if p.done_ then []
    else
      let out =
        if Buffer.length p.line > 0 then (
          let line = Buffer.contents p.line in
          Buffer.clear p.line;
          handle_line p line [])
        else []
      in
      List.rev (flush_event p out)
end

module type S = sig
  module Io : Cloudflare_runtime.IO

  type t

  val run : t -> ('a, 'b) Model.t -> 'a -> 'b Io.t
  val run_json : t -> string -> Jsont.json -> Jsont.json Io.t
  val run_bytes : t -> string -> Jsont.json -> string Io.t
end
