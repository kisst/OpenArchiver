# kisst/integration

This branch is a temporary build for running a current Open Archiver while our PRs and selected
third-party PRs wait for upstream review. It is never proposed upstream. Every included PR is a
`--no-ff` merge (`Merge upstream PR #N`) or a single `backport upstream PR #N` commit, so a PR
upstream has merged can be dropped by rebuilding the branch without it.

Base: `upstream/main` at v0.6.2 (1903f17), built 2026-12-01; #427 and #415 added the same day.

## Rebuild recipe

1. `git switch -C kisst/integration upstream/main`
2. Merge, in this order, every PR below that upstream still hasn't merged.
3. Re-apply the fork-only commits.
4. Regenerate `docs/api/openapi.json` with `node packages/backend/scripts/generate-openapi-spec.mjs`. Never run prettier on that file.

Resolving the conflicts:

- **Search PRs (#531 to #536):** every filter adds the next field beside the previous one. Keep both sides, and union the sort enums and `sortableAttributes`.
- **`packages/backend/package.json`:** each PR adds its own `test:*` script line. Keep all of them.

## Contents

### Our own PRs

| PR | What | Kind |
|---|---|---|
| #528 | IMAP checkpoint never passes un-archived messages | fix |
| #529 | Lone surrogates replaced before jsonb insert | fix |
| #530 | Restart API and frontend when either process dies | fix |
| #465 | "All sources" view on archived emails | feature |
| #466 | Remember the preferred matching strategy | feature |
| #467 | Email count and storage per source | feature |
| #531 | Sort by sender or subject | feature |
| #532 | Filter by folder | feature |
| #533 | Filter by thread | feature |
| #534 | Filter by Cc and Bcc | feature |
| #535 | Sort and filter by size | feature |
| #536 | Filter by tags | feature |
| #537 | Archived-on date in the email view | feature |

### Third-party PRs

| PR | What | How |
|---|---|---|
| #517 | Sandbox the email preview iframe (stored XSS) | merge |
| #512 | Skip a message that fails after retries instead of ending the folder | hand-port on #528 |
| #510 | `contentType: false` from mailparser no longer crashes ingest | adapted onto #529's `toStorableText` |
| #429 | Top Senders: facet values sorted by count, limit 1000 | merge |
| #349 | Raw email sent as base64 instead of a serialized Buffer | merge |
| #307 | `autocomplete="off"` on the search box | merge |
| #427 | Signed and encrypted emails stored byte-exact | guard and detector only; no status columns, migration or badges |
| #415 | Compact list view with configurable columns (the default view) | merge; search page re-composed by hand on top of #531 to #536 |

### Fork-only commits

These are never upstreamed.

- **Migration `kisst_0001_fork_reconcile`:** for databases that ran the old `feat/kisst-fork-bundle` image. Drop it once production has applied it and no other DB still needs it.
- **Workflow `.github/workflows/kisst-integration-image.yml`:** every push to this branch builds
  the image as is (linux/amd64) and pushes it to `ghcr.io/kisst/openarchiver` with the tags
  `integration`, `integration-<short sha>` and `integration-<YYYY-MM-DD>`. It can also be run
  by hand from the Actions tab.
- **Integration fixups:**
  - regenerated OpenAPI spec
  - sort test expects `sizeBytes`
  - `svelte-check` type fix for #349

### Reviewed and left out (2026-12-01)

- **Already fixed upstream:** #485, #181, #424, #391, #348, #404
- **Duplicates:**
  - #513 (dup of #510)
  - #363 (weaker than #429)
  - #515 (we keep #530)
- **Not used here (provider or setup):**
  - #495 (163.com)
  - #502 (PST)
  - #538 (OAuth)
  - #524 (mTLS)
  - #352 (unix socket)
  - #274 (compose)
  - #437, #337, #314, #264 (OAuth/Gmail/M365)
  - #309, #249 (offline)
  - #323, #239 (translations)
- **Too risky or too large to carry:**
  - #358 (unique index without a migration)
  - #179 (2 migrations)
  - #186
  - #235 (UID 10001 against host UID 1000)
  - #423
- **Partly left out:** the rest of #427 (status columns, migration 0041, which clashes with upstream's own 0041, and the badges).
