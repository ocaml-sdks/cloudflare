(** Workflows, written in OCaml: durable programs made of steps, which
    survive restarts, retry failed steps, and can sleep or wait for events
    for days.

    {[
      let () =
        Cloudflare_workflow.define "Order" ~params:order_jsont ~output:Jsont.string
          (fun _env event step ->
            let open Lwt.Syntax in
            let* id = Cloudflare_workflow.Step.do_ step "reserve" Jsont.string (fun _ -> reserve event.payload) in
            let* () = Cloudflare_workflow.Step.sleep step "cool down" "1 minute" in
            let* e = Cloudflare_workflow.Step.wait_for_event step "approval" ~type_:"approved" Jsont.json in
            Cloudflare_workflow.Step.do_ step "ship" Jsont.string (fun _ -> ship id))
    ]}

    The class must also be declared in the wrangler configuration
    ([[[workflows]]], with [class_name]) and exported by the bundle:
    [worker-bundle --workflow Order ...]. Instances are created and managed
    through a Workflow binding ([Cloudflare_worker_bindings.Workflow]).

    {b Replay.} After a sleep, an event or a restart, the runtime runs the
    function again from the start: steps that completed return their
    stored result instead of running again. So, outside steps, the
    function must be deterministic (no clock, no randomness, no I/O), and
    step results go through their JSON encoding (the codecs given to
    {!Step.do_}). *)

type 'a event = {
  payload : 'a;
  timestamp : float;  (** ms since the epoch *)
  instance_id : string;
  workflow_name : string;
}

exception Non_retryable of string
(** Raised by a step (or by the workflow), fails the instance at once,
    without retrying ([NonRetryableError] in JS). *)

module Step : sig
  type t

  type context = { name : string; count : int;  (** occurrences of this name so far *) attempt : int  (** from 1 *) }
  type backoff = Constant | Linear | Exponential

  type retries = {
    limit : int;
    delay : string;  (** e.g. ["10 seconds"] *)
    backoff : backoff option;
  }

  val do_ : ?retries:retries -> ?timeout:string -> t -> string -> 'a Jsont.t -> (context -> 'a Lwt.t) -> 'a Lwt.t
  (** [do_ step name codec f]: run [f] once (retried if it fails), or
      return its stored result if the step already completed. A step that
      still fails after its retries is [Cloudflare_lwt.Error (Runtime _)];
      one that raised {!Non_retryable} raises it again. *)

  val sleep : t -> string -> string -> unit Lwt.t
  (** [sleep step name duration], e.g. ["1 minute"], ["3 days"]. *)

  val sleep_until : t -> string -> float -> unit Lwt.t
  (** Until a time, in ms since the epoch. *)

  type 'a event = { payload : 'a; timestamp : float; type_ : string }

  val wait_for_event : ?timeout:string -> t -> string -> type_:string -> 'a Jsont.t -> 'a event Lwt.t
  (** Wait for an event of type [type_], sent with
      [Cloudflare_worker_bindings.Workflow.Instance.send_event]. On timeout (default 24
      hours), [Cloudflare_lwt.Error (Runtime _)]. *)
end

val define :
  string ->
  params:'p Jsont.t ->
  output:'o Jsont.t ->
  (Cloudflare_worker.env -> 'p event -> Step.t -> 'o Lwt.t) ->
  unit
(** [define name ~params ~output run]: implement Workflow class [name].
    Call during initialisation, before [Cloudflare_worker.run]. *)
