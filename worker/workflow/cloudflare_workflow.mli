(** Workflows, written in OCaml.

    A {b Workflow} is a program made of {b steps}, which Cloudflare runs
    durably: it survives restarts, retries the steps that fail, and can
    sleep or wait for an event for days. Each run of a Workflow is an
    {b instance}, started with a parameter. This one reserves an item,
    waits a minute, waits for an approval, then ships the item:
    {[
      module Step = Cloudflare_workflow.Step

      let () =
        Cloudflare_workflow.define "Order" ~params:Jsont.string ~output:Jsont.string (fun _env event step ->
            let open Lwt.Syntax in
            let item = event.payload in
            let* reserved = Step.do_ step "reserve" Jsont.string (fun _ -> Lwt.return ("reserved " ^ item)) in
            let* () = Step.sleep step "cool down" "1 minute" in
            let* approval = Step.wait_for_event step "approval" ~type_:"approved" Jsont.string in
            Step.do_ step "ship" Jsont.string (fun _ ->
                Lwt.return (reserved ^ ", approved by " ^ approval.payload)))
    ]}

    {b Replay.} After a sleep, an event or a restart, the runtime runs the
    function again from the start. The steps that have completed return
    their stored result instead of running again, which is why each step
    has a codec. Outside steps, the function must therefore be
    deterministic: no clock, no randomness, no I/O.

    The wrangler configuration declares the Workflow in a [[[workflows]]]
    section, whose [class_name] is the name given to {!define}, and the
    bundle exports it: [worker-bundle --workflow Order]. Instances are
    created and driven through the Workflow binding,
    [Cloudflare_worker_bindings.Workflow].
    {{:https://ocaml-sdks.github.io/cloudflare/cloudflare-api/durable_objects.html}RPC,
    Durable Objects, Workflows and Containers} shows both sides. *)

type 'a event = {
  payload : 'a;  (** The instance's parameter. *)
  timestamp : float;
      (** When the instance was created, in milliseconds since the Unix epoch. *)
  instance_id : string;  (** The instance's id. *)
  workflow_name : string;
      (** The name of the Workflow, as given to {!define}. *)
}
(** The event that starts an instance. *)

exception Non_retryable of string
(** Raised by a step or by the Workflow's function, [Non_retryable msg]
    fails the instance at once, with the message [msg], without retrying
    the step. It is JavaScript's [NonRetryableError]. *)

(** The steps of a Workflow. *)
module Step : sig
  type t
  (** The means to run the steps of an instance. *)

  type context = {
    name : string;  (** The step's name. *)
    count : int;
        (** How many times a step of this name has run in the instance, this one included. *)
    attempt : int;  (** The number of this attempt, counted from 1. *)
  }
  (** What a step's function is told about the step. *)

  type backoff =
    | Constant
    | Linear
    | Exponential  (** How the delay between the attempts of a step grows. *)

  type retries = {
    limit : int;
        (** How many times the step is retried after its first attempt. *)
    delay : string;
        (** The delay between attempts, such as ["10 seconds"], which [backoff] makes grow. *)
    backoff : backoff option;
        (** How the delay grows. [None] leaves Cloudflare's default. *)
  }
  (** How a failing step is retried. *)

  val do_ :
    ?retries:retries ->
    ?timeout:string ->
    t ->
    string ->
    'a Jsont.t ->
    (context -> 'a Lwt.t) ->
    'a Lwt.t
  (** [do_ step name codec f] runs the step [name], whose function is [f],
      and returns its result. When the step has already completed, in an
      earlier run of the function, [do_] returns its result, stored with
      [codec], without running [f] again.

      When [f] fails, the step is retried as [retries] says: by default, 5
      retries, with a delay of 10 seconds that grows exponentially. [timeout]
      limits each attempt, by default to ["10 minutes"]. If [f] still fails
      after its retries, the promise fails with
      [Cloudflare_lwt.Error (Runtime msg)]. If [f] raises {!Non_retryable},
      it is not retried, and [do_] raises {!Non_retryable} again. *)

  val sleep : t -> string -> string -> unit Lwt.t
  (** [sleep step name duration] pauses the instance for [duration], such
      as ["1 minute"] or ["3 days"]. *)

  val sleep_until : t -> string -> float -> unit Lwt.t
  (** [sleep_until step name time] pauses the instance until [time], in
      milliseconds since the Unix epoch. *)

  type 'a event = {
    payload : 'a;  (** The event's payload. *)
    timestamp : float;
        (** The event's timestamp, in milliseconds since the Unix epoch. *)
    type_ : string;  (** The event's type. *)
  }
  (** An event sent to an instance. *)

  val wait_for_event :
    ?timeout:string ->
    t ->
    string ->
    type_:string ->
    'a Jsont.t ->
    'a event Lwt.t
  (** [wait_for_event step name ~type_ codec] pauses the instance until it
      receives an event of type [type_], sent with
      [Cloudflare_worker_bindings.Workflow.Instance.send_event], and
      decodes its payload with [codec]. If no event comes within
      [timeout], 24 hours by default, the promise fails with
      [Cloudflare_lwt.Error (Runtime msg)]. *)
end

val define :
  string ->
  params:'p Jsont.t ->
  output:'o Jsont.t ->
  (Cloudflare_worker.env -> 'p event -> Step.t -> 'o Lwt.t) ->
  unit
(** [define name ~params ~output run] implements the Workflow [name]. Each
    instance calls [run] with the Worker's environment, the event that
    started it, whose payload is decoded with [params], and the means to
    run steps. The instance's result is [run]'s result, encoded with
    [output]. Call [define] during initialisation, before
    [Cloudflare_worker.run]; it raises [Invalid_argument] after. *)
