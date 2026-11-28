// Worker entry point. Import order matters: modules are evaluated in order,
// and the prelude must set things up before the loader (ocaml.js) starts.
import { ready } from "./prelude.js";
import "./ocaml.js";
import "./postlude.js";
import { DurableObject } from "cloudflare:workers";

// Initialisation runs at global scope, where no I/O is possible; wait for
// it here, before any request. If the OCaml program fails to initialise
// (or never calls Cloudflare_worker.run), the top-level await does not
// settle and the Worker fails to start, with the error in the logs.
const handlers = await ready;

function handler(name) {
  return (...args) => {
    const h = handlers[name];
    if (!h) throw new Error(`no ${name} handler registered by the OCaml program`);
    return h(...args);
  };
}

export default {
  fetch: handler("fetch"),
  queue: handler("queue"),
  scheduled: handler("scheduled"),
};

// The base of each Durable Object class defined in OCaml (see
// Cloudflare_durable_object.define); worker-bundle appends one
// `export class NAME extends durableObject("NAME") {}` per class.
const reserved = new Set(["constructor", "fetch", "alarm", "webSocketMessage", "webSocketClose", "webSocketError", "connect"]);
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
          proto[m] = function (...args) {
            const f = this.impl.methods[m];
            if (!f) throw new Error(`Durable Object ${name} has no method ${m}`);
            return f(...args);
          };
    }
    fetch(request) {
      if (!this.impl.fetch) throw new Error(`Durable Object ${name} has no fetch handler`);
      return this.impl.fetch(request);
    }
    alarm(info) {
      if (!this.impl.alarm) throw new Error(`Durable Object ${name} has no alarm handler`);
      return this.impl.alarm(info);
    }
  };
}
