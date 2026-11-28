# Census of the Workers runtime declarations: which methods translate to
# OCaml without per-method curation? Usage: python3 -I census.py runtime.json
import json, sys, re, collections

decls = json.load(open(sys.argv[1]))["decls"]
by_name = {d["name"]: d for d in decls}

families = [
    ("KV", r"^KVNamespace"), ("R2", r"^R2"), ("D1", r"^D1"), ("Queues", r"^(Queue|Message|MessageBatch|MessageSendRequest)"),
    ("Durable Objects", r"^DurableObject"), ("Cache", r"^(Cache|CacheStorage)$"), ("HTMLRewriter", r"^(HTMLRewriter|Element$|Comment$|Text$|Doctype$|DocumentEnd$|EndTag$)"),
    ("Fetcher/ExecutionContext", r"^(Fetcher|ExecutionContext|ScheduledController)$"), ("Workers AI", r"^Ai(Gateway)?$"),
    ("Vectorize", r"^Vectorize"), ("Hyperdrive", r"^Hyperdrive"), ("Analytics Engine", r"^AnalyticsEngine"),
    ("Workflows", r"^Workflow"), ("Images", r"^Images"), ("Email", r"^(ForwardableEmailMessage|EmailMessage|SendEmail)"),
    ("Rate limiting", r"^RateLimit"), ("Secrets store", r"^SecretsStore"),
]

def is_nullish(t): return t.get("kw") in ("null", "undefined", "void")

def strip_nullable(t):
    if "union" in t:
        rest = [u for u in t["union"] if not is_nullish(u)]
        if len(rest) == 1: return strip_nullable(rest[0])
    return t

def simple(t, tparams):
    t = strip_nullable(t)
    if "kw" in t: return t["kw"] in ("string", "number", "boolean", "void", "undefined", "null", "bigint")
    if "lit" in t: return True
    if "array" in t: return simple(t["array"], tparams)
    if "ref" in t:
        if t["ref"] in tparams: return False
        if t["ref"] in ("Promise", "Array", "ReadonlyArray"): return all(simple(a, tparams) for a in t["args"])
        target = by_name.get(t["ref"])
        if target and target["kind"] == "type" and not target["typeParams"]: return simple(target["type"], tparams)
        return not t["args"]
    if "union" in t:
        return all("lit" in u or is_nullish(u) for u in t["union"])  # enum of literals
    return False

def issues(member, overloaded, class_tparams):
    sig = member["sig"]
    tp = set(class_tparams) | {p["name"] for p in sig["typeParams"]}
    out = []
    if overloaded: out.append("overloaded")
    if sig["typeParams"] or any(simple_ref_is_tparam(p["type"], tp) for p in sig["params"]): out.append("generic")
    if any(not simple(p["type"], tp) and "union" in strip_nullable(p["type"]) for p in sig["params"]): out.append("union param")
    if "union" in strip_nullable(unpromise(sig["returns"])) and not simple(unpromise(sig["returns"]), tp): out.append("union return")
    if not out and not (all(simple(p["type"], tp) for p in sig["params"]) and simple(sig["returns"], tp)): out.append("other type")
    return out

def unpromise(t):
    return t["args"][0] if t.get("ref") == "Promise" and t["args"] else t

def simple_ref_is_tparam(t, tp):
    t = strip_nullable(t)
    return t.get("ref") in tp or ("array" in t and simple_ref_is_tparam(t["array"], tp))

rows = []
total = collections.Counter()
for fam, rx in families:
    ds = [d for d in decls if d["kind"] in ("interface", "class") and re.search(rx, d["name"]) and not d["web"]]
    methods = 0; plain = 0; reasons = collections.Counter(); documented = 0
    for d in ds:
        ms = [m for m in d["members"] if m["member"] == "method"]
        counts = collections.Counter(m["name"] for m in ms)
        seen = set()
        for m in ms:
            if m["name"] in seen: continue
            seen.add(m["name"])
            methods += 1
            if m["sig"]["doc"]: documented += 1
            iss = issues(m, counts[m["name"]] > 1, [t["name"] for t in d["typeParams"]])
            if not iss: plain += 1
            for i in iss: reasons[i] += 1
    total["methods"] += methods; total["plain"] += plain; total["documented"] += documented
    for k, v in reasons.items(): total[k] += v
    rows.append((fam, len(ds), methods, plain, documented, dict(reasons)))

print(f"{'family':26} {'decls':>5} {'methods':>7} {'plain':>5} {'doc':>4}  needs curation because")
for fam, nd, m, p, doc, r in rows:
    print(f"{fam:26} {nd:5} {m:7} {p:5} {doc:4}  {', '.join(f'{k} {v}' for k, v in sorted(r.items()))}")
print(f"{'TOTAL':26} {'':5} {total['methods']:7} {total['plain']:5} {total['documented']:4}  " +
      ", ".join(f"{k} {total[k]}" for k in ("overloaded", "generic", "union param", "union return", "other type")))
