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
3. If the error comes from the lockfile itself (missing or wrongly nested packages), regenerate
   `package-lock.json` from the repository root with exactly this command:
   ```bash
   rm -rf node_modules codegen/node_modules package-lock.json
   npm install --package-lock-only --ignore-scripts --no-audit --no-fund
   npm ci
   ```
   Never edit `package-lock.json` by hand, and do not change it any other way. Before the PR is
   created, the workflow regenerates the lockfile with the same command and rejects the PR if the
   result differs from yours.

   Record the regeneration and the reason in the fixes log.
4. Identify which plugin component failed to build:
   - `build:emitter` failures are TypeScript compile errors in the emitter under
     `codegen/emitter/src/`. Update the emitter code for the changed TypeSpec or emitter API.
   - `build:generator` failures are C# compile errors in the generator project under
     `codegen/generator/`, including the visitors in `codegen/generator/src/Visitors/`.
     Update the C# code for the changed generator API.
