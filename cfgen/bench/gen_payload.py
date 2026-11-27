# Generate a synthetic "list DNS records" response (Cloudflare v4 envelope).
import json, random, sys
random.seed(42)
n = int(sys.argv[1])
no_null = "--no-null" in sys.argv
types = ["A", "AAAA", "CNAME", "TXT", "MX"]
def rec(i):
    t = random.choice(types)
    content = {"A": f"192.0.2.{i % 256}", "AAAA": f"2001:db8::{i:x}", "CNAME": f"target{i}.example.net",
               "TXT": "v=spf1 include:_spf.example.com ~all " + "x" * random.randint(0, 80), "MX": f"mail{i}.example.com"}[t]
    r = {"id": "%032x" % random.getrandbits(128), "name": f"host{i}.example.com", "type": t, "content": content,
         "proxiable": t in ("A", "AAAA", "CNAME"), "proxied": random.random() < 0.5, "ttl": random.choice([1, 300, 3600]),
         "settings": {}, "meta": {}, "comment": (f"record {i}" if no_null else None) if random.random() < 0.7 else f"record {i}",
         "tags": [f"team:{random.choice(['a','b','c'])}"] if random.random() < 0.3 else [],
         "created_on": "2026-01-02T03:04:05.678901Z", "modified_on": "2026-02-03T04:05:06.789012Z"}
    if t == "MX": r["priority"] = 10
    return r
print(json.dumps({"result": [rec(i) for i in range(n)], "success": True, "errors": [], "messages": [],
                  "result_info": {"page": 1, "per_page": n, "count": n, "total_count": n, "total_pages": 1}}))
