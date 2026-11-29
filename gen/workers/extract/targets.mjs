// The Workers that service bindings point to, for typed RPC:
//
//   node targets.mjs ENV.d.ts > targets.json
//
// `wrangler types`, given the target Workers' configurations too, types a
// service binding as Service<typeof import("PATH").default> (or
// .ClassName for a named entrypoint). For each PATH, this resolves the
// source file (relative to ENV.d.ts; .ts, .tsx, .js, or index.*) and
// extracts its declarations with extract.mjs: {PATH: {decls}}.

import fs from "node:fs";
import path from "node:path";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const env = process.argv[2];
const text = fs.readFileSync(env, "utf8");
const here = path.dirname(fileURLToPath(import.meta.url));
const out = {};
for (const m of text.matchAll(/import\(["']([^"']+)["']\)/g)) {
  const spec = m[1];
  if (spec in out || !spec.startsWith(".")) continue;
  const base = path.resolve(path.dirname(env), spec);
  const candidates = [base, ...[".ts", ".tsx", ".mts", ".js", ".mjs"].flatMap((e) => [base + e, path.join(base, "index" + e)])];
  const file = candidates.find((f) => fs.existsSync(f) && fs.statSync(f).isFile());
  if (!file || file.endsWith(".d.ts")) continue;
  out[spec] = JSON.parse(execFileSync(process.execPath, [path.join(here, "extract.mjs"), file], { encoding: "utf8", maxBuffer: 1 << 28 }));
}
process.stdout.write(JSON.stringify(out));
