// Worker entry point. Import order matters: modules are evaluated in order,
// and the prelude must set things up before the loader (ocaml.js) starts.
import { ready } from "./prelude.js";
import "./ocaml.js";
import "./postlude.js";
import { DurableObject, WorkerEntrypoint, WorkflowEntrypoint } from "cloudflare:workers";
import { NonRetryableError } from "cloudflare:workflows";
import { EmailMessage } from "cloudflare:email";
import { connect } from "cloudflare:sockets";

// For Cloudflare_email_message.make and Cloudflare_socket.connect (OCaml cannot
// import modules).
globalThis.__cloudflare_EmailMessage = EmailMessage;
globalThis.__cloudflare_connect = connect;

// Initialisation runs at global scope, where no I/O is possible; wait for
// it here, before any request. If the OCaml program fails to initialise
// (or never calls Cloudflare_worker.run), the top-level await does not
// settle and the Worker fails to start, with the error in the logs.
const handlers = await ready;

function handler(name) {
  return (...args) => {
    // run's handlers, or those added by libraries (Cloudflare_email, …)
    const h = handlers[name] ?? handlers.extraHandlers?.[name];
    if (!h) throw new Error(`no ${name} handler registered by the OCaml program`);
    return h(...args);
  };
}

// The default entry point is a class, so that the OCaml program's RPC
// methods (Cloudflare_worker.run ~methods) can be called through service
// bindings. Like those of Durable Objects, they must be on the prototype.
class Entrypoint extends WorkerEntrypoint {
  fetch(request) { return handler("fetch")(request, this.env, this.ctx); }
  queue(batch) { return handler("queue")(batch, this.env, this.ctx); }
  scheduled(controller) { return handler("scheduled")(controller, this.env, this.ctx); }
  email(message) { return handler("email")(message, this.env, this.ctx); }
  tail(events) { return handler("tail")(events, this.env, this.ctx); }
}
const reserved = new Set([
  "constructor", "fetch", "alarm", "queue", "scheduled", "tail", "tailStream", "trace", "email", "test", "connect",
  "webSocketMessage", "webSocketClose", "webSocketError", "then", "dup", "env", "ctx",
  "__proto__", "prototype", "toString", "valueOf", "hasOwnProperty", "isPrototypeOf", "propertyIsEnumerable",
  "toLocaleString", "__defineGetter__", "__defineSetter__", "__lookupGetter__", "__lookupSetter__",
]);
for (const m of Object.keys(handlers.methods ?? {})) {
  if (!reserved.has(m))
    Object.defineProperty(Entrypoint.prototype, m, {
      value: function (...args) { return handlers.methods[m](this.env, this.ctx, ...args); },
      writable: true,
      configurable: true,
    });
}
export default Entrypoint;

// The base of each Durable Object class defined in OCaml (see
// Cloudflare_durable_object.define); worker-bundle appends one
// `export class NAME extends durableObject("NAME") {}` per class.
function durableObject(name) {
  return class extends DurableObject {
    constructor(ctx, env) {
      super(ctx, env);
      const create = handlers.durableObjects?.[name];
      if (!create) throw new Error(`Durable Object class ${name} is not defined by the OCaml program`);
      this.impl = create(ctx, env);
      // RPC methods must be on the prototype: add them on first use.
      const proto = Object.getPrototypeOf(this);
      for (const m of Object.keys(this.impl.methods))
        if (!reserved.has(m) && !Object.hasOwn(proto, m))
          Object.defineProperty(proto, m, {
            value: function (...args) {
              const f = this.impl.methods[m];
              if (!f) throw new Error(`Durable Object ${name} has no method ${m}`);
              return f(...args);
            },
            writable: true,
            configurable: true,
          });
    }
    fetch(request) {
      if (!this.impl.fetch) throw new Error(`Durable Object ${name} has no fetch handler`);
      return this.impl.fetch(request);
    }
    alarm(info) {
      if (!this.impl.alarm) throw new Error(`Durable Object ${name} has no alarm handler`);
      return this.impl.alarm(info);
    }
    // Events of hibernatable WebSockets (state.acceptWebSocket).
    webSocketMessage(ws, message) {
      if (!this.impl.webSocketMessage) throw new Error(`Durable Object ${name} has no WebSocket handlers`);
      return this.impl.webSocketMessage(ws, message);
    }
    webSocketClose(ws, code, reason, wasClean) {
      if (!this.impl.webSocketClose) throw new Error(`Durable Object ${name} has no WebSocket handlers`);
      return this.impl.webSocketClose(ws, code, reason, wasClean);
    }
    webSocketError(ws, error) {
      if (!this.impl.webSocketError) throw new Error(`Durable Object ${name} has no WebSocket handlers`);
      return this.impl.webSocketError(ws, error);
    }
  };
}

// The base of each Workflow class defined in OCaml (see
// Cloudflare_workflow.define); worker-bundle appends one
// `export class NAME extends workflow("NAME") {}` per class.
function workflow(name) {
  return class extends WorkflowEntrypoint {
    run(event, step) {
      const run = handlers.workflows?.[name];
      if (!run) throw new Error(`Workflow class ${name} is not defined by the OCaml program`);
      return run(event, step, this.env, NonRetryableError);
    }
  };
}
