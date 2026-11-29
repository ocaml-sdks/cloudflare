# RPC, Durable Objects, Workflows and Containers

Stateful and long-running Workers, and calls between Workers.

## RPC, service bindings and Durable Objects

`Cloudflare_rpc` (`cloudflare-worker.rpc`) describes a method once,
`Method.v name arg_codec result_codec`, for its callers (`call`) and its
implementation (`implement`). Arguments and results travel as JS values
(their JSON encoding), so JS code can call OCaml methods
(`stub.name(arg)`) and the other way round. `call_js`/`implement_js` take
raw JS values.

- **Service bindings** (`Cloudflare_worker.Service`, `cloudflare-worker`):
  - `fetch` goes to the other Worker's `fetch` handler;
  - `call` calls its RPC methods. For an OCaml Worker, these are
    `Cloudflare_worker.run ~methods`, implemented with the Worker's `env`
    and `ctx`.
  - The entry point's default export is a `WorkerEntrypoint` class, with
    the methods on its prototype.
  - `checks/svc_check` binds a Worker to itself. It checks fetch,
    methods (including 2^40+1 and an exception raised by a method), JS
    calls, an unknown method, and the Cache API, under both compilers.
- **Calls on stubs** go through `Cloudflare_js.meth_call`
  (`o[m](...args)`). `Js.Unsafe.meth_call` uses
  `Function.prototype.apply`, which an RPC stub takes for a remote method
  named `apply`.

### Typed RPC to TypeScript Workers

`cloudflare-gen-env --wrangler wrangler.toml DIR target/wrangler.toml…` (or
`worker/gen-env.sh`, with the same arguments, in this repository) takes the
configurations of the Workers that service bindings point to. With them,
`wrangler types` types each such binding as
`Service<typeof import("…/src/index").default>`.
- `gen/workers/extract/targets.mjs` extracts the target's TypeScript source.
  The checker infers unannotated parameter and return types; private
  members are skipped.
- `cloudflare-gen-env` then generates, in `env.ml`, a module with one function per
  RPC method of the target's entrypoint class (e.g.
  `Env.Calc.add : Calc.t -> float -> float -> float Lwt.t`). Its types
  come from the same generator as the runtime bindings.
  - Every function returns `Lwt.t`: RPC calls always return promises.
  - `fetch`, `queue` and the other handlers are not methods.
  - `Env.Calc.service` gives the plain `Cloudflare_worker.Service.t`.
- Types imported from the target's other local modules are followed;
  types from libraries become JSON values. Bindings to OCaml Workers stay
  untyped `Cloudflare_worker.Service.t`s: share `Cloudflare_rpc.Method`s between
  the two instead.
- `checks/rpc_check` (an OCaml Worker and a TypeScript Worker in one
  `wrangler dev` session) checks, under both compilers:
  - an inferred return type;
  - an optional argument;
  - interface arguments and results;
  - a tagged union;
  - an inferred array;
  - an exception thrown in TypeScript;
  - `fetch` through the same binding.

### Durable Objects

`Cloudflare_durable_object` (`cloudflare-worker.durable-object`) both calls
Durable Objects and implements them in OCaml.

- **Callers:** `Namespace` (`id_from_name`, `id_from_string`,
  `new_unique_id`, `get`, `get_by_name`) gives a stub. `Stub.fetch` sends
  it a request, and `Stub.call` calls a method.
- **Methods** are `Cloudflare_rpc` methods.
- **Implementation:** `define "Counter" (fun state env -> instance ~fetch
  ~alarm ~methods ())`, before `Cloudflare_worker.run`.
  - The class must also be exported by the bundle: `worker-bundle
    --durable-object Counter`, since JS classes are exported statically.
  - The JS class creates one OCaml instance per object, and puts the
    methods on its prototype on first use, where workerd's RPC looks for
    them.
  - Several objects can share an isolate, and so the OCaml globals: keep
    per-object state in the closure.
- **`State` and `Storage`:**
  - key-value storage (values through jsont);
  - alarms (times in ms, as floats);
  - SQL (`Storage.Sql.exec`/`run`, synchronous, with D1's parameter type;
    `transaction_sync` rolls back if its function raises);
  - `block_concurrency_while`, `wait_until`.
- **Errors:** an exception inside the object reaches an OCaml caller as
  `Cloudflare_lwt.Error (Runtime "Failure(...)")`, and workerd logs it.
- `checks/do_check` checks all this in local workerd, under both
  compilers:
  - isolation between objects;
  - persistence across requests;
  - ids;
  - a value of 2^40+1, exact under wasm;
  - an exception raised in the object;
  - fetch;
  - storage listing;
  - SQL, including a rolled-back transaction and an SQL error;
  - an alarm firing.

## Workflows

`Cloudflare_workflow` (`cloudflare-worker.workflow`) writes Workflows in
OCaml. These are durable programs made of steps: they survive restarts,
retry failed steps, and sleep or wait for events.

- **Defining a workflow:** `define "Order" ~params ~output (fun env event
  step -> …)`, with jsont codecs for the payload and the output.
- **Steps:**
  - `Step.do_ ?retries ?timeout step name codec f`;
  - `Step.sleep`, `Step.sleep_until`;
  - `Step.wait_for_event ?timeout step name ~type_ codec`.
  - Step results go through their codecs, because on replay the runtime
    returns the stored result instead of running the step again. Outside
    steps, the function must be deterministic.
- **Failing for good:** raising `Non_retryable msg` fails the instance at
  once (the runtime's `NonRetryableError`), also when a step raises it.
- **Exporting:** like Durable Objects, the class must be exported:
  `worker-bundle --workflow Order`.
- **Instances** are created and managed through the generated
  `Cloudflare_worker_bindings.Workflow`.
- `checks/wf_check` (driven by `run.sh` against `wrangler dev`) checks,
  under both compilers:
  - a step that fails once and succeeds on its retry;
  - a sleep;
  - waiting for an event sent through the binding;
  - the typed output;
  - a non-retryable failure (the instance ends with `WorkflowFatalError`);
  - terminating an instance.

## Containers

A Durable Object class declared with `[[containers]]` has a container:
`Cloudflare_durable_object.State.container` gives a `Cloudflare_worker_bindings.Container.t`
(generated), with which to:
- start it, or stop it with `destroy`;
- reach its ports (`get_tcp_port`, a `Cloudflare_worker.Service.t`);
- run commands (`exec`: stdout and stderr as bytes, exit code);
- `inspect` it.

`checks/container_check` checks this in `wrangler dev`, which builds the
image (a BusyBox HTTP server) with Docker, under both compilers. Containers
need the Workers Paid plan on the edge, so they're checked locally only:
- the first request starts the container;
- a GET reaches its port 8080;
- `exec` returns stdout, stderr and an exit code of 3;
- `inspect` and `destroy` work.
