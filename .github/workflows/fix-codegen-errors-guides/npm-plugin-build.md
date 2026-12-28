# Category 3 — npm / build errors (plugin compilation)

## Symptom

Errors during `npm ci` or `npm run build` in the codegen plugin, or `tsp compile` failing with
import-not-found for `@typespec/*` or `@azure-tools/*` packages because the lockfile installs them
in an unexpected location (for example, nested under `codegen/node_modules` instead of the root).

## Cause

Version incompatibilities after a generator update, breaking API changes in the TypeSpec SDK, or a
stale `package-lock.json` that no longer matches the updated `package.json` dependencies.

## Fix

1. Check `codegen/package.json` for version mismatches.
2. Delete `node_modules` only, then reinstall from the existing lockfile:
   ```powershell
   npm ci
   npm run build -w codegen
   ```
3. If `npm ci` succeeds but `@typespec/http-client-csharp` is installed under `codegen/node_modules`,
   fix any build step that assumes it is installed at the root. Do not rebuild the dependency tree
   just to move a package.
4. If the lockfile needs updating, start from the generator update branch's existing
   `package-lock.json`. From the repository root, using the workflow's Node.js and npm versions, run:
   ```bash
   rm -rf node_modules codegen/node_modules &&
     npm install --package-lock-only --ignore-scripts --no-audit --no-fund &&
     npm ci
   ```
   Never delete or hand-edit `package-lock.json`. Keeping it as npm's starting point avoids a
   full dependency resolution, which can fail with `Cannot read properties of null (reading
   'edgesOut')`. If the update still fails with `edgesOut`, report the failing command, Node.js
   and npm versions, and error instead of trying again without the lockfile.

   The verifier starts from the same target-branch lockfile and rejects a different result.
   Record any lockfile update and the reason in the fixes log.
5. Identify which plugin component failed to build:
   - `build:emitter` failures are TypeScript compile errors in the emitter under
     `codegen/emitter/src/`. Update the emitter code for the changed TypeSpec or emitter API.
   - `build:generator` failures are C# compile errors in the generator project under
     `codegen/generator/`, including the visitors in `codegen/generator/src/Visitors/`.
     Update the C# code for the changed generator API.
