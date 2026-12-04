# KNOWN_ISSUES — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> Status and verification are separate. Several "fixed" items are labelled by the source docs;
> where a fix is not confirmed, it is marked. Contradictions are left open (see `staging/07`).

## Existing bugs
- `PORTING_STATUS.md` §Known bugs (line 29): **"None yet in the port; the scaffold has no gameplay behaviour."** — **contradicted** by the crash/fix log (see `staging/07` **CONFLICT-143**, unresolved).
- **Slice-2 rendering deviations** (`STATE.md` §Known slice-2 rendering deviations, lines 72–75):
  - quartz glass uses the legacy transparent cube instead of the source's frame renderer;
  - pillar UV rotation is not yet applied;
  - matrix-frame special renderer is not yet added.
- **Three client/server crashes** recorded and fixed (see below) — `PORTING_LOG.md` lines 101–147.

## Known root causes
- **Render recursion** — `StackOverflowError: Rendering item`; `renderInventoryBlock`→`renderBlockAsItem` recursion; fixed with a manual `Tessellator` box (`PORTING_LOG.md` "Client crash fix 3-1").
- **Controller see-through** — forced `renderAllFaces`; **cable connections stale** — live compute; **hit box** — override `setBlockBoundsBasedOnState`/`getSelectedBoundingBoxFromPool` (`PORTING_LOG.md` "Client fix 3-2").
- **Chunk-load `StackOverflowError`** — `TileCableBase.validate()` probed unloaded chunks; guard with `ChunkProvider.chunkExists` + lazy rebuild (`PORTING_LOG.md` "Client fix 3-3"; record **`TE-009`**).
- **Smoke harness noise** — offline Forge version-check `JsonSyntaxException` excluded by prefix; early smoke FAILs traced to exit-code/log checks (`PORTING_LOG.md` lines 46–47).
- **Quartz placement test failures** — `evidence\smoke-20261204-163404.txt`/`163447.txt` FAIL → later PASS (`evidence\smoke-20261204-164108.txt`).

## Failed fixes
- **None explicitly labelled "failed"** in the docs; the close fix for render recursion required replacing the recursive approach (a rejected approach, `staging/05_REJECTED_APPROACHES.md`).
- **Repeated smoke failures** on the same hook/log/exit checks before PASS: `smoke-20261204-155202` (4 failures), `155836` (2), `160130` (4), then PASS `160313` (audit §M).
- **Repeated quartz read-back failures** before PASS: `163317`, `163404`, `163447`, then PASS `164108`.

## Unresolved problems
- **Phase 2 per-slice sweep** not closed (`API_DELTA.md` §6 "IN PROGRESS"); `API_DELTA.md` §J table is out of date vs STATE (audit §Q).
- **Client verification** of every slice: `WAITING-USER` (`TEST_MATRIX.md` §Client-only checklist, lines 91–99).
- **Dangling evidence references** — `TEST_MATRIX.md`/`FINAL_REPORT.md` cite non-existent files (`staging/07` **CONFLICT-169**).
- **Slice-3 artifact hash ambiguity** — `d56e03a7…` (STATE) vs `d229f08f…` (evidence), plus fixes 3-1/3-2/3-3 (`staging/07` **CONFLICT-141**).
- **`mcmod.info` stale** (`1.6.2` while code is 1.6.4-era) (`STATE.md` lines 106–107).
- **Legal/permission** unresolved; **integrations** stubbed.
- **Decisions still owned by the user** (`PORTING_LOG.md` lines 149–155): licence; which optional integrations to restore; whether a 1.6.4 world save must load; whether obsolete numeric-ID config keys should be removed or kept inert.
