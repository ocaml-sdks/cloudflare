open Js_of_ocaml
open Js_of_ocaml_lwt
module J = Cloudflare_js

type any = Js.Unsafe.any

type 'a event = {
  payload : 'a;
  timestamp : float;
  instance_id : string;
  workflow_name : string;
}

exception Non_retryable of string

let time_of_date d =
  if J.absent d then 0. else J.float (J.meth_call d "getTime" [||])

(* Lwt to JS promise; synchronous and async Non_retryable become a NonRetryableError. *)
let promise non_retryable f =
  Cloudflare_stream.promise_of_lwt
    (Lwt.catch f (function
      | Non_retryable msg ->
          let err = Js.Unsafe.new_obj non_retryable [| J.js_str msg |] in
          Lwt.fail
            (Js.Js_error.Exn (Js.Js_error.of_error (Js.Unsafe.coerce err)))
      | e -> Lwt.fail e))

module Step = struct
  type t = { step : any; non_retryable : any }
  type context = { name : string; count : int; attempt : int }
  type backoff = Constant | Linear | Exponential
  type retries = { limit : int; delay : string; backoff : backoff option }

  let int v = if J.absent v then 0 else int_of_float (J.float v)

  let context c =
    let step = if J.absent c then c else Js.Unsafe.get c "step" in
    let get o k =
      if J.absent o then Js.Unsafe.inject Js.undefined else Js.Unsafe.get o k
    in
    {
      name =
        (let n = get step "name" in
         if J.absent n then "" else J.str n);
      count = int (get step "count");
      attempt = int (get c "attempt");
    }

  let config retries timeout =
    let retries =
      Option.map
        (fun r ->
          J.obj
            [
              ( "limit",
                Some
                  (Js.Unsafe.inject (Js.number_of_float (float_of_int r.limit)))
              );
              ("delay", Some (J.js_str r.delay));
              ( "backoff",
                Option.map
                  (fun b ->
                    J.js_str
                      (match b with
                      | Constant -> "constant"
                      | Linear -> "linear"
                      | Exponential -> "exponential"))
                  r.backoff );
            ])
        retries
    in
    match (retries, timeout) with
    | None, None -> None
    | _ ->
        Some
          (J.obj
             [ ("retries", retries); ("timeout", Option.map J.js_str timeout) ])

  let do_ ?retries ?timeout s name codec f =
    let callback =
      Js.Unsafe.callback_with_arity 1 (fun (ctx : any) ->
          promise s.non_retryable (fun () ->
              Lwt.bind
                (f (context ctx))
                (fun v -> Lwt.wrap (fun () -> J.encode codec v))))
    in
    let args =
      match config retries timeout with
      | None -> [| J.js_str name; Js.Unsafe.inject callback |]
      | Some c -> [| J.js_str name; c; Js.Unsafe.inject callback |]
    in
    (* A step failing with NonRetryableError fails the workflow with it. *)
    Lwt.catch
      (fun () ->
        Lwt.map
          (J.decode ~what:("result of step " ^ name) codec)
          (Promise.to_lwt (Promise.of_any (J.meth_call s.step "do" args))))
      (function
        | Js.Js_error.Exn e ->
            Lwt.fail
              (J.error
                 (J.message ~what:("step " ^ name)
                    (Js.Unsafe.inject (Js.Js_error.to_error e))))
        | Promise.Rejected e ->
            let e = Promise.error_to_any e in
            let msg = J.message ~what:("step " ^ name) e in
            let ename =
              if J.absent e then ""
              else
                J.opt J.str (Js.Unsafe.get e "name") |> Option.value ~default:""
            in
            (* The runtime serialises the step's error: its class becomes a
               "NonRetryableError: " prefix of the message. *)
            let prefix = "NonRetryableError: " in
            if ename = "NonRetryableError" then Lwt.fail (Non_retryable msg)
            else if String.starts_with ~prefix msg then
              Lwt.fail
                (Non_retryable
                   (String.sub msg (String.length prefix)
                      (String.length msg - String.length prefix)))
            else Lwt.fail (J.error msg)
        | e -> Lwt.fail e)

  let sleep s name duration =
    Lwt.map ignore
      (J.call ~what:("sleep " ^ name) s.step "sleep"
         [| J.js_str name; J.js_str duration |])

  let sleep_until s name t =
    Lwt.map ignore
      (J.call ~what:("sleepUntil " ^ name) s.step "sleepUntil"
         [| J.js_str name; Js.Unsafe.inject (Js.number_of_float t) |])

  type 'a event = { payload : 'a; timestamp : float; type_ : string }

  let wait_for_event ?timeout s name ~type_ codec =
    let options =
      J.obj
        [
          ("type", Some (J.js_str type_));
          ("timeout", Option.map J.js_str timeout);
        ]
    in
    Lwt.map
      (fun e ->
        {
          payload =
            J.decode
              ~what:("payload of event " ^ type_)
              codec
              (Js.Unsafe.get e "payload");
          timestamp = time_of_date (Js.Unsafe.get e "timestamp");
          type_ = J.str (Js.Unsafe.get e "type");
        })
      (J.call ~what:("waitForEvent " ^ name) s.step "waitForEvent"
         [| J.js_str name; options |])
end

let define name ~params ~output run =
  Cloudflare_worker.Exports.add "workflows" name
    (Js.Unsafe.inject
       (Js.Unsafe.callback_with_arity 4
          (fun (event : any) (step : any) (env : any) (non_retryable : any) ->
            promise non_retryable (fun () ->
                let ev =
                  {
                    payload =
                      J.decode
                        ~what:("params of workflow " ^ name)
                        params
                        (Js.Unsafe.get event "payload");
                    timestamp = time_of_date (Js.Unsafe.get event "timestamp");
                    instance_id = J.str (Js.Unsafe.get event "instanceId");
                    workflow_name =
                      (let n = Js.Unsafe.get event "workflowName" in
                       if J.absent n then name else J.str n);
                  }
                in
                Lwt.bind
                  (run env ev { Step.step; non_retryable })
                  (fun v -> Lwt.wrap (fun () -> J.encode output v))))))
