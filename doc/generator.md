# The generator

The REST API bindings in `api/` are generated from Cloudflare's OpenAPI
specification, by `cloudflare-gen`. It is a front end of
[openapi-gen](https://github.com/ocaml-sdks/openapi-gen), whose own
guide, `doc/generator.md`, describes how schemas, operations, request
bodies and pages become OCaml. This guide covers what is specific to
Cloudflare: updating the specification, correcting it, and the rules
that Cloudflare's specification needs.

## Regenerating the bindings

```sh skip
gen/gen-api.sh
```

regenerates `api/` from three files:

- `gen/spec/openapi.json`, Cloudflare's specification, at the version
  recorded in `gen/spec/VERSION`;
- `gen/overrides.json`, corrections to the specification;
- `gen/groups.json`, groups for the few operations that have none.

The output is committed, so building the packages needs neither the
specification nor the generator. CI runs the script and checks that it
changes nothing.

## Updating the specification

```sh skip
gen/update-spec.sh        # or gen/update-spec.sh REV
```

fetches the specification from Cloudflare's
[api-schemas](https://github.com/cloudflare/api-schemas) repository, at
its latest commit or at `REV`, regenerates `api/`, and prints what
changed in the OCaml interfaces: the modules, values and types removed
or added, with openapi-gen's `openapi-gen-diff`. `openapi-gen-diff -v
OLD NEW`, which the script runs without `-v`, lists their names. Review the
changes with `git diff`, then commit `gen/spec/` and `api/` together.

A weekly workflow, `.github/workflows/spec-update.yml`, does this on its
own. It pushes the result to the branch `spec-update`, opens or updates
a pull request with the summary, and starts CI on it.

Names are stable across updates: a type is renamed when Cloudflare
renames or changes its schema, and very rarely otherwise.

## Correcting the specification

The specification does not always match what the API sends. When a
response fails to decode, or a request is rejected, fix the
specification in `gen/overrides.json`, then regenerate. Each key is a
JSON pointer into the specification, and its value a JSON merge patch
applied there. A key starting with `_` is a comment. This entry makes a
DNS record's comment nullable:

```json
"_dns-records_comment": "The API returns \"comment\": null for records without a comment (observed 2026-11-27 on list and get).",
"/components/schemas/dns-records_comment": {
  "nullable": true
}
```

Other corrections so far: deleting a missing R2 object returns
`"result": null`, D1 query parameters can be any JSON value and not only
strings, and an R2 object's size is a float, since it can exceed
wasm_of_ocaml's integers.

## What is specific to Cloudflare

`gen/src/cloudflare_profile.ml` describes Cloudflare's conventions to
openapi-gen:

- **Groups and names.** Operations are grouped, and named, after the
  specification's `x-fern-sdk-group-name` and `x-fern-sdk-method-name`
  extensions, which Cloudflare's own SDKs use. The first part of a group
  name is the area: `dns.records` is the submodule `Records` of
  `Cloudflare_api_dns`, in the library `cloudflare-api.dns`.
- **The envelope.** Cloudflare wraps each result in an object with
  `success`, `errors`, `messages`, `result` and, for lists,
  `result_info`. Operations return the `result` part, and the runners
  check the rest. A `DELETE` whose result the specification declares as
  an object without members returns `unit`.
- **Documentation.** Each operation's documentation lists the API token
  permissions it accepts and the plans it is available on.
- **Scopes.** When an account-level and a zone-level operation of a group
  have the same name, they get `_account` and `_zone` suffixes.

**Operations without a group.** Of the specification's operations, a
few hundred have no group. Nearly all of these are account- or
zone-specific copies of operations that also exist with a combined path,
`/{account_or_zone}/{account_or_zone_id}/…`. The combined form is
generated, with an `account_or_zone` argument, so the copies are left
out. This lists the rulesets of a zone:

```ocaml
let zone_rulesets ~zone_id =
  Cloudflare_lwt.all (Cloudflare_lwt.Client.from_env ())
    (Cloudflare_api_rulesets.list ~account_or_zone:Zones ~account_or_zone_id:zone_id ())
```

The other two, the NEL settings, get their group from `gen/groups.json`.
Their function names come from the HTTP method and the path, as in
Cloudflare's SDKs: `list`, `get`, `create`, `update`, `edit`, `delete`,
or the name of an action.

None of the other operations is skipped. An operation that takes either
a JSON or a multipart body gets two functions, such as `update` and
`update_multipart`: they are few, and the generator's count of
operations includes both.

## The Workers bindings

`cloudflare-gen-workers` generates the
[Worker bindings](generated-bindings.md) with the same type and codec
generation, from the TypeScript declarations of the Workers runtime
instead of an OpenAPI specification.
