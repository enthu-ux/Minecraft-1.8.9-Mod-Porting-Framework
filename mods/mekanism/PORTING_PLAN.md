# PORTING_PLAN — Mekanism

> Derived only from the frozen evidence in `staging/`. The plan is a **continuation + repair** of the
> original author's unreleased 1.8.9 branch (`STATE.md` → "Mission"). Milestone/gate process is governed by
> `docs/core/PORTING_WORKFLOW.md`; verification by `docs/core/VALIDATION_AND_TESTING.md`.
> Unresolved items are marked, never filled in.

## Porting milestones

Source: `PORTING_STATUS.md`, `STATE.md`, `FEATURE_LEDGER.md` (`staging/_audit/mekanism.md` §D, §E).

- **Phase 0 — preflight / toolchain.** JDK 8 + Gradle 2.7 wrapper + ForgeGradle 2.1, offline; MIT licence
  credited. Gate passed ("license cleared (MIT), toolchain proven (compiles + server boots)").
- **Phase 1 — inventory.** Module structure, registries, proxies, coremod, assets, multipart.
- **Phase 2/3 — delta + plan.** Done "at subsystem level" (`STATE.md`).
- **Phase 4 — implementation loop (current).** Currently "fixing **P0 dedicated-server crashes**"
  (`STATE.md` → "Current phase"). Recorded work: `PORTING_LOG.md` BUILD-1..BUILD-3 (toolchain/build),
  FIX-1..FIX-9 (crash/visual/behaviour fixes), and the P0 gate ("dedicated server boots clean and loads all
  3 modules").
- **Phase 5+ (referenced, not reconciled).** `BUILD_AND_DEPLOY.md` names an "Asset linter (Phase 5 step 7)"
  and `TEST_MATRIX.md` "Phase 5 step 7", but `STATE.md`'s phase progression stops at Phase 4. Phase naming
  is **not reconciled** (`staging/_audit/mekanism.md` §Q).

### Subsystem-level milestone ledger

`FEATURE_LEDGER.md` A1–A31 is the granular plan; most rows are strategy `verify`, not `reimplement`
(`FEATURE_LEDGER.md` intro). Documented status (`staging/_audit/mekanism.md` §C):

- Settled on the server smoke: A1 bootstrap, A2 coremod, A3 config, A4 block/item registries (fixed),
  A5 TEs + registration (fixed), A7 RF (cofh) integration (fixed).
- Not yet established: A6 energy network; A8 BuildCraft/IC2/other integrations; A9 gas system; A10 infuse
  system; A11–A31 (transmitters, multipart, multiblocks, machines, chemical machines, recipes, ore dict,
  GUI/containers, networking, entities, chunkloading, security/frequency, worldgen, commands, keybinds,
  sounds, JEI, rendering, lang, generators, tools) — all status "unknown".

### Remaining/not-started milestone list (`PORTING_STATUS.md` → "Not started")

1. Client rendering/asset parity audit.
2. Per-feature gameplay parity (user-driven bug list).
3. Multipart/transmitter subsystem audit.
4. World gen / multiblock / networking verification.
5. Release-artifact test in a real non-dev Prism install (after deploy).

Also open (`PORTING_STATUS.md` → "In progress"): "Dedicated-server smoke test hardening"
(`PORTING/smoke-test.ps1`, `PORTING/rcon.py`); "First user-visible deployment for in-game testing"
(contradicted by `STATE.md`; see `staging/07_DOCUMENTATION_CONFLICTS.md` `CONFLICT-069`).

## Dependencies between milestones

- **No explicit dependency graph is stated** in the port docs (`NOT STATED`). The plan is subsystem-level
  (`STATE.md` → "Phase 2/3 (delta + plan) done at subsystem level").
- **Implicit ordering observed:**
  - Phase 0 (toolchain/licence) precedes every build/run step.
  - The P0 crash pass (FIX-1..FIX-9) precedes the "first user-visible deployment" and any user in-game test
    (`STATE.md`; `USER_TEST_CHECKLIST.md`).
  - The multipart audit is blocked on the **partially-migrated** MCMultiPart layer being finished
    (`FEATURE_LEDGER.md` intro and "Top risks" (2)).
  - Client rendering/asset parity (not started) presupposes the asset linter and the client-side relocation
    work already done in FIX-1/FIX-2/FIX-6.
  - Release-artifact Prism test is explicitly "after deploy" (`PORTING_STATUS.md`).
- **Risk-driven dependencies** (`FEATURE_LEDGER.md` "Top risks"): (1) client-only leakage in server-loaded
  classes (candidates `Gas`, `InfuseType`, `PartSidedPipe`); (2) partially migrated multipart layer;
  (3) dedicated-server-authored logic; (4) rendering/assets parity; (5) networking/GUI sync correctness.

## Required investigations (unresolved API/behaviour questions)

Cross-referenced from `staging/06_UNRESOLVED_QUESTIONS.md` and `staging/_audit/mekanism.md` §H, §O.

- **RISK-1 / `NET-010` — which force-loaded SERVER classes still carry client-only member types.**
  `PORTING_LOG.md` → "Open / deferred": "**PartSidedPipe / Gas / InfuseType**: contain client-only types
  (`TextureAtlasSprite`, `OBJProperty`) in signatures/fields. Lazy resolution means they have **not** crashed
  the server so far; to be verified as more of the server path is exercised." → `UQ-NET-5` (UNVERIFIED).
- **Multipart migration completeness** — ForgeMultipart → MCMultiPart is only "partially-migrated"
  (`FEATURE_LEDGER.md` intro); full transmitter audit not started.
- **Client/asset parity** — not started (`PORTING_STATUS.md`); the CTM "missingno" (`P0-6`/FIX-6) is the only
  documented rendering defect so far.
- **Asset-linter truth** — does `PORTING/asset-lint.ps1` exist and run clean? Contradiction
  `CONFLICT-067` (`TEST_MATRIX.md` "not yet written" vs `BUILD_AND_DEPLOY.md` / FIX-6 "Currently: 0 missing
  (372 JSON files)"). Investigation: confirm the file exists and re-run it.
- **`/mk version` presence** — contradiction `CONFLICT-068` (`FEATURE_LEDGER.md` A24 vs FIX-9). Investigation:
  search the source for the command.
- **Deployed-artifact identity** — contradiction `CONFLICT-069`/`CONFLICT-074`; crash reports load
  `MekanismAll-1.8.9-9.0.1.homebaked.jar`, which `BUILD_AND_DEPLOY.md` says is "**not** deployed".
  Investigation: confirm which jar produced the crash reports and what is actually in Prism.
- **`shouldRefresh` exclusion set** — `facing`/`active`/`recipe` are excluded because they come from
  `getActualState`; the full property set is not documented (`TE-002`; `UQ-TE-1`).
- **Energy network / gas / infuse behaviour** (A6/A9/A10) — status unknown; no verified behaviour documented.
- **Unverified upstream-shared-bug assumption** — `ASSUMPTIONS.md` assumption 4 ("Upstream 1.8.9 shares the
  same bugs … checked against GitHub `1.8.9` branch") cites **no evidence artifact** (`staging/_audit/mekanism.md` §O).
- **Save compatibility** — `ASSUMPTIONS.md` "SAVE COMPAT": "no requirement to load 1.7.10 worlds; registry
  names/NBT preserved regardless" — asserted, no test cited (`staging/_audit/mekanism.md` §O).

## Implementation scope (in / out of scope; exclusions)

**In scope (documented):**
- Continuation + repair of `Mekanism-1.8.9/` (Mekanism + Generators + Tools) against the 1.7.10 reference.
- The P0 fix set P0-1..P0-9 (FIX-1..FIX-9) and BUILD-1..BUILD-3.
- The not-started audits above.

**Out of scope / deliberate exclusions (documented):**
- **All Dropbox/update/donator/auto-updater code removed** (user request; `P0-9`, FIX-9). This includes the
  `/mk version|latest|news` command path (`FEATURE_LEDGER.md` A24 still references it — contradiction
  `CONFLICT-068`, referenced not resolved).
- **Loading 1.7.10 worlds** — not required (`ASSUMPTIONS.md` "SAVE COMPAT").
- **Launching the client** — "Never use `runClient` (user directive). Server-side smoke test only; user does
  in-game testing." (`STATE.md` → "Session notes"; `BUILD_AND_DEPLOY.md` → "Smoke test").
- **`MekanismAll-<ver>.jar`** — combined dev jar, "**is not** deployed"; the three split jars are the
  deployment artifacts (`BUILD_AND_DEPLOY.md` → "Build"; `ASSUMPTIONS.md` assumption 5). (Contradicted by the
  crash reports; `CONFLICT-074`.)
- **Full 1.7.10 build parity** — not a goal; this is a 1.8.9 continuation.

**Unknown scope:** BuildCraft/IC2/other-integration parity (A8) — details `NOT STATED`.
