// Extract the declarations of the Workers runtime .d.ts to JSON.
//
//   node extract.mjs RUNTIME.d.ts > runtime.json
//
// Each top-level declaration becomes { name, kind, doc, web, typeParams,
// extends, members | type }. Types are JSON trees ({ref, args}, {union},
// {lit}, {array}, {fn}, {object}, {kw}, ...), with {raw} as a fallback.
// "web" is true when TypeScript's lib.webworker.d.ts declares the same name,
// i.e. for web-standard APIs, as opposed to Cloudflare-specific ones.

import ts from "typescript";
import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const file = process.argv[2];
const text = fs.readFileSync(file, "utf8");
// An implementation file (a Worker's source, for typed service bindings) is
// read through a program: its checker infers the types of unannotated
// parameters and results.
const implementation = !file.endsWith(".d.ts");
const program = implementation
  ? ts.createProgram([file], {
      target: ts.ScriptTarget.Latest,
      module: ts.ModuleKind.ESNext,
      moduleResolution: ts.ModuleResolutionKind.Bundler,
      allowJs: true,
      strict: true,
      noEmit: true,
      skipLibCheck: true,
    })
  : null;
const checker = program ? program.getTypeChecker() : null;
const sf = program ? program.getSourceFile(file) : ts.createSourceFile(file, text, ts.ScriptTarget.Latest, true);
const printer = ts.createPrinter();

// An inferred type, as a type node: printed, then parsed again (type()
// needs nodes with source text).
function inferred(t, node) {
  const tn = checker.typeToTypeNode(t, node, ts.NodeBuilderFlags.NoTruncation);
  if (!tn) return { kw: "any" };
  const text = printer.printNode(ts.EmitHint.Unspecified, tn, sf);
  const tmp = ts.createSourceFile("inferred.ts", "type T = " + text + ";", ts.ScriptTarget.Latest, true);
  return type(tmp.statements[0].type);
}

// Names declared by the web platform (TypeScript's own lib).
const webLib = path.join(path.dirname(require.resolve("typescript")), "lib.webworker.d.ts");
const webSf = ts.createSourceFile(webLib, fs.readFileSync(webLib, "utf8"), ts.ScriptTarget.Latest, true);
const webNames = new Set();
for (const s of webSf.statements) if (s.name) webNames.add(s.name.text);

// Comment parts: text, and {@link X} (whose target is in .name, not .text).
const part = (c) =>
  ts.isJSDocLink(c) || ts.isJSDocLinkCode(c) || ts.isJSDocLinkPlain(c)
    ? `{@link ${c.name ? c.name.getText() : ""}${c.text ? " " + c.text : ""}}`
    : c.text ?? "";
const doc = (node) => {
  const docs = ts.getJSDocCommentsAndTags(node).filter(ts.isJSDoc);
  if (docs.length === 0) return null;
  return docs
    .map((d) => {
      const comment = typeof d.comment === "string" ? d.comment : (d.comment ?? []).map(part).join("");
      const tags = (d.tags ?? []).map((t) => {
        const c = typeof t.comment === "string" ? t.comment : (t.comment ?? []).map(part).join("");
        const name = t.name ? " " + t.name.getText() : "";
        return `@${t.tagName.text}${name} ${c}`.trim();
      });
      return [comment, ...tags].filter((x) => x).join("\n");
    })
    .join("\n\n");
};

function type(t) {
  if (!t) return { kw: "any" };
  switch (t.kind) {
    case ts.SyntaxKind.StringKeyword: return { kw: "string" };
    case ts.SyntaxKind.NumberKeyword: return { kw: "number" };
    case ts.SyntaxKind.BooleanKeyword: return { kw: "boolean" };
    case ts.SyntaxKind.BigIntKeyword: return { kw: "bigint" };
    case ts.SyntaxKind.VoidKeyword: return { kw: "void" };
    case ts.SyntaxKind.UndefinedKeyword: return { kw: "undefined" };
    case ts.SyntaxKind.NullKeyword: return { kw: "null" };
    case ts.SyntaxKind.AnyKeyword: return { kw: "any" };
    case ts.SyntaxKind.UnknownKeyword: return { kw: "unknown" };
    case ts.SyntaxKind.NeverKeyword: return { kw: "never" };
    case ts.SyntaxKind.ObjectKeyword: return { kw: "object" };
    case ts.SyntaxKind.SymbolKeyword: return { kw: "symbol" };
    case ts.SyntaxKind.LiteralType: {
      const l = t.literal;
      if (l.kind === ts.SyntaxKind.NullKeyword) return { kw: "null" };
      if (ts.isStringLiteral(l)) return { lit: l.text };
      if (ts.isNumericLiteral(l)) return { lit: Number(l.text) };
      if (
        ts.isPrefixUnaryExpression(l) &&
        l.operator === ts.SyntaxKind.MinusToken &&
        ts.isNumericLiteral(l.operand)
      )
        return { lit: -Number(l.operand.text) };
      if (l.kind === ts.SyntaxKind.TrueKeyword) return { lit: true };
      if (l.kind === ts.SyntaxKind.FalseKeyword) return { lit: false };
      return { raw: t.getText() };
    }
    case ts.SyntaxKind.TypeOperator:
      if (t.operator === ts.SyntaxKind.ReadonlyKeyword) return type(t.type);
      return { raw: t.getText() };
    case ts.SyntaxKind.ParenthesizedType: return type(t.type);
    case ts.SyntaxKind.UnionType: return { union: t.types.map(type) };
    case ts.SyntaxKind.IntersectionType: return { inter: t.types.map(type) };
    case ts.SyntaxKind.ArrayType: return { array: type(t.elementType) };
    case ts.SyntaxKind.TupleType: return { tuple: t.elements.map((e) => type(ts.isNamedTupleMember(e) ? e.type : e)) };
    case ts.SyntaxKind.TypeReference:
      return { ref: t.typeName.getText(), args: (t.typeArguments ?? []).map(type) };
    case ts.SyntaxKind.ExpressionWithTypeArguments:
      return { ref: t.expression.getText(), args: (t.typeArguments ?? []).map(type) };
    case ts.SyntaxKind.FunctionType:
      return { fn: signature(t) };
    case ts.SyntaxKind.TypeLiteral:
      return { object: members(t.members) };
    default:
      return { raw: t.getText() };
  }
}

const param = (p) => ({
  name: p.name.getText(),
  optional: !!p.questionToken || !!p.initializer,
  rest: !!p.dotDotDotToken,
  type: !p.type && checker ? inferred(checker.getTypeAtLocation(p), p) : type(p.type),
});

const typeParams = (n) =>
  (n.typeParameters ?? []).map((tp) => ({
    name: tp.name.text,
    constraint: tp.constraint ? type(tp.constraint) : null,
    default: tp.default ? type(tp.default) : null,
  }));

const signature = (s) => ({
  typeParams: typeParams(s),
  params: s.parameters.map(param),
  returns:
    !s.type && checker && (ts.isMethodDeclaration(s) || ts.isFunctionDeclaration(s))
      ? inferred(checker.getReturnTypeOfSignature(checker.getSignatureFromDeclaration(s)), s)
      : type(s.type),
  doc: doc(s),
});

function memberName(n) {
  if (!n) return null;
  if (ts.isStringLiteral(n) || ts.isNumericLiteral(n) || ts.isIdentifier(n)) return n.text;
  return n.getText();
}

function members(ms) {
  const out = [];
  for (const m of ms) {
    const name = memberName(m.name);
    const flags = ts.getCombinedModifierFlags(m);
    if (flags & (ts.ModifierFlags.Private | ts.ModifierFlags.Protected) || (name && name.startsWith("#"))) continue;
    const isStatic = (ts.getCombinedModifierFlags(m) & ts.ModifierFlags.Static) !== 0;
    const readonly = (ts.getCombinedModifierFlags(m) & ts.ModifierFlags.Readonly) !== 0;
    if (ts.isMethodSignature(m) || ts.isMethodDeclaration(m)) {
      out.push({ member: "method", name, static: isStatic, optional: !!m.questionToken, sig: signature(m) });
    } else if (ts.isPropertySignature(m) || ts.isPropertyDeclaration(m)) {
      const mtype = !m.type && checker ? inferred(checker.getTypeAtLocation(m), m) : type(m.type);
      out.push({ member: "property", name, static: isStatic, readonly, optional: !!m.questionToken, type: mtype, doc: doc(m) });
    } else if (ts.isGetAccessor(m)) {
      const mtype = !m.type && checker ? inferred(checker.getTypeAtLocation(m), m) : type(m.type);
      out.push({ member: "property", name, static: isStatic, readonly: true, optional: false, type: mtype, doc: doc(m) });
    } else if (ts.isConstructorDeclaration(m) || ts.isConstructSignatureDeclaration(m)) {
      out.push({ member: "constructor", sig: signature(m) });
    } else if (ts.isCallSignatureDeclaration(m)) {
      out.push({ member: "call", sig: signature(m) });
    } else if (ts.isIndexSignatureDeclaration(m)) {
      out.push({ member: "index", key: type(m.parameters[0].type), type: type(m.type) });
    } else if (ts.isSetAccessor(m)) {
      // the getter gives the type
    } else {
      out.push({ member: "other", raw: m.getText().slice(0, 200) });
    }
  }
  return out;
}

const heritage = (n) =>
  (n.heritageClauses ?? []).flatMap((h) => h.types.map(type));

const decls = [];
function visit(statements, prefix) {
  for (const s of statements) {
    const base = s.name ? s.name.text : null;
    const name = base && prefix ? prefix + "." + base : base;
    const common = { name, doc: doc(s), web: base !== null && webNames.has(base) };
    if (ts.isInterfaceDeclaration(s)) {
      decls.push({ ...common, kind: "interface", typeParams: typeParams(s), extends: heritage(s), members: members(s.members) });
    } else if (ts.isClassDeclaration(s)) {
      const flags = ts.getCombinedModifierFlags(s);
      const abstract = (flags & ts.ModifierFlags.Abstract) !== 0;
      const exportDefault = (flags & ts.ModifierFlags.ExportDefault) === ts.ModifierFlags.ExportDefault;
      decls.push({ ...common, name: common.name ?? "default", kind: "class", abstract, exportDefault,
                   typeParams: typeParams(s), extends: heritage(s), members: members(s.members) });
    } else if (ts.isTypeAliasDeclaration(s)) {
      decls.push({ ...common, kind: "type", typeParams: typeParams(s), type: type(s.type) });
    } else if (ts.isFunctionDeclaration(s)) {
      decls.push({ ...common, kind: "function", sig: signature(s) });
    } else if (ts.isVariableStatement(s)) {
      for (const d of s.declarationList.declarations)
        decls.push({ name: d.name.getText(), doc: doc(s), web: webNames.has(d.name.getText()), kind: "variable", type: type(d.type) });
    } else if (ts.isModuleDeclaration(s)) {
      const modName = s.name.getText().replace(/^['"]|['"]$/g, "");
      const fullMod = prefix ? prefix + "." + modName : modName;
      decls.push({ ...common, name: fullMod, kind: "module" });
      if (s.body && ts.isModuleBlock(s.body)) visit(s.body.statements, fullMod);
    } else if (ts.isEnumDeclaration(s)) {
      decls.push({ ...common, kind: "enum", members: s.members.map((m) => m.name.getText()) });
    }
  }
}
visit(sf.statements, null);
// For an implementation file: the declarations of the other local modules
// of the program too (types imported from them), but not of libraries.
if (program)
  for (const other of program.getSourceFiles())
    if (other !== sf && !other.isDeclarationFile && !other.fileName.includes("/node_modules/")) {
      const before = decls.length;
      visit(other.statements, null);
      // only the main file's default export is the entrypoint
      for (const d of decls.slice(before)) if (d.exportDefault) d.exportDefault = false;
    }
process.stdout.write(JSON.stringify({ source: path.basename(file), decls }, null, 1));
