module W = Cloudflare_worker_eio

(* Without cstruct's C primitives (see the interface). *)
let new_buffer n =
  Cstruct.of_bigarray (Bigarray.Array1.create Bigarray.char Bigarray.c_layout n)

let buffer_to_string buf n = String.init n (Cstruct.get_char buf)

(* Copy from [t.pending] into [buf]. *)
let blit_pending pending off buf =
  let k = min (Cstruct.length buf) (String.length pending - off) in
  for i = 0 to k - 1 do
    Cstruct.set_char buf i pending.[off + i]
  done;
  k

module Source = struct
  type t = {
    next : unit -> string option;
    mutable pending : string;
    mutable off : int;
  }

  let read_methods = []

  let rec single_read t buf =
    if t.off >= String.length t.pending then (
      match t.next () with
      | None -> raise End_of_file
      | Some c ->
          t.pending <- c;
          t.off <- 0;
          single_read t buf)
    else
      let k = blit_pending t.pending t.off buf in
      t.off <- t.off + k;
      if t.off >= String.length t.pending then (
        t.pending <- "";
        t.off <- 0);
      k
end

let of_stream s =
  let ops = Eio.Flow.Pi.source (module Source) in
  Eio.Resource.T
    ({ Source.next = W.Stream.reader s; pending = ""; off = 0 }, ops)

let to_stream flow =
  let buf = new_buffer 65536 in
  W.Stream.of_chunks (fun () ->
      match Eio.Flow.single_read flow buf with
      | n -> Some (buffer_to_string buf n)
      | exception End_of_file -> None)

module Socket_flow = struct
  type t = { s : W.Socket.t; src : Source.t }

  let read_methods = []
  let single_read t buf = Source.single_read t.src buf

  let single_write t bufs =
    let s =
      String.concat ""
        (List.map (fun b -> buffer_to_string b (Cstruct.length b)) bufs)
    in
    W.Socket.write t.s s;
    String.length s

  (* Not Eio.Flow.Pi.simple_copy, which may use Cstruct.create. *)
  let copy t ~src =
    let buf = new_buffer 65536 in
    let rec loop () =
      match Eio.Flow.single_read src buf with
      | n ->
          W.Socket.write t.s (buffer_to_string buf n);
          loop ()
      | exception End_of_file -> ()
    in
    loop ()

  let shutdown t = function
    | `Send -> W.Socket.close_write t.s
    | `Receive -> ()
    | `All -> W.Socket.close t.s
end

let of_socket s =
  let ops = Eio.Flow.Pi.two_way (module Socket_flow) in
  (Eio.Resource.T
     ( {
         Socket_flow.s;
         src =
           { Source.next = (fun () -> W.Socket.read s); pending = ""; off = 0 };
       },
       ops )
    :> Eio.Flow.two_way_ty Eio.Resource.t)
