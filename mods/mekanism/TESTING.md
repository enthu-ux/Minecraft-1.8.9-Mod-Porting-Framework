# TESTING — Mekanism

> Status and verification are kept separate (`docs/core/VALIDATION_AND_TESTING.md` §2). Verification labels:
> `ASSERTED` / `BUILD_VERIFIED` / `SERVER_VERIFIED` / `USER_ATTESTED` / `PARTIALLY_VERIFIED` / `UNVERIFIED` / `REJECTED`. Client
> behaviour is **never** `VERIFIED` by an agent run — the corpus contains **no agent-run client test**
> (`staging/00_DOCUMENTATION_INVENTORY.md` §0.2, §3). Evidence: `staging/_audit/mekanism.md` §J; records.

## Build results

- **Compile:** `BUILD SUCCESSFUL` (`BUILD_VERIFIED`). `PORTING_STATUS.md` → "Verification ledger"; `STATE.md`.
- **Reobfuscation:** verified — `func_145839_a` present; reobfuscation discipline documented in
  `BUILD_AND_DEPLOY.md` → "Reobfuscation / jar verification" (`javap -p` expect `func_*`, no dev names, no
  `dependancies.info`, no test/probe classes, `mcmod.info` 1.8.9). Cross-refs: `BUILD-002`/`BUILD-005`/`BUILD-006`
  (framework rules `R-E1`).
- **Release jars produced:** `BUILD_VERIFIED` (`PORTING_STATUS.md` → "Completed": "Build green; release jars
  produced.").
- **Build cmds** (`BUILD_AND_DEPLOY.md` → "Build"):
  `.\gradlew.bat coreJar toolsJar generatorsJar --offline --console=plain`.
- **Evidence logs actually present and read** (`staging/_audit/mekanism.md` §J):
  - `mekanism/PORTING/evidence/runServer-stdout.log` — ends with "BUILD SUCCESSFUL", `:runServer`,
    ForgeGradle 2.1.3 banner. **It does not contain the asserted `Done (` string.**
  - `mekanism/PORTING/evidence/runServer-stderr.log` — only deprecation/`sun.misc` warnings ("7 warnings").
  - `NOT STATED`: no smoke-test PASS/FAIL text file is present in `PORTING/evidence/` — "only
    `runServer-stdout.log` and `runServer-stderr.log` exist."

## Runtime testing (client/server)

- **Client launches are forbidden.** `STATE.md` → "Session notes": "Never use `runClient` (user directive).
  Server-side smoke test only; user does in-game testing." (`BUILD_AND_DEPLOY.md` → "Smoke test" blockquote.)
- **Client-side results are `USER_ATTESTED` only:**
  - P0-7 (portable-teleporter disconnect) — "fixed (user-verified)" (`CONFLICT`-free; `PORTING_STATUS.md`).
  - P0-8 (Factory Installer) — "user-confirmed fixed" (`PORTING_STATUS.md`; `STATE.md`).
- **Manual in-game test hand-off:** `USER_TEST_CHECKLIST.md` sections 0–4 (startup → world → items → machines
  → energy → rendering) + a bug-report template (`staging/_audit/mekanism.md` §A, §J).
- **Server boot claim:** `Done (2.200s)!`, `Mod loaded.`; modules `Loaded MekanismGenerators module.` /
  `Loaded MekanismTools module.` (`PORTING_STATUS.md`; `STATE.md` "What works right now"). The docs cite this
  as being in `run/logs/latest.log`, which was **not part of the audited doc set** (`staging/_audit/mekanism.md` §J).
- `TEST_MATRIX.md` status: A1–A5, A7 = `PASS` (SRV); A24 = `AUTO (smoke)`; all other rows `TODO`/`N/A`
  (25 rows `TODO`: A6, A9–A23, A25–A31; A8 `N/A`).

## Dedicated server testing

- **Scripted headless smoke** (`BUILD_AND_DEPLOY.md` → "Smoke test"): headless dedicated server in
  `Mekanism-1.8.9\run\`; waits for `Done (`; RCON battery:
  `forge tps`, `list`, `mk`, `mk help`, `mk debug`, `time query gametime`; asserts logs; evidence to
  `PORTING/evidence/`; `rcon.py` retries ~30 s.
- **Documented PASS** (`STATE.md` → "What works right now (evidence)"): smoke test "→ **PASS**: boot + RCON
  battery (`forge tps`=20 TPS, `list`, `mk`/`mk help`/`mk debug`, `time query gametime`), no
  classloading/invalid-side errors." (`SERVER_VERIFIED`, documentation-asserted.)
- **Documents:** `PORTING/smoke-test.ps1` (7484 B), `PORTING/rcon.py` (1849 B) — `PORTING_STATUS.md` →
  "In progress": "Dedicated-server smoke test hardening".
- **Crash reports present** in `mekanism/Mekanism-1.8.9/run/crash-reports/` (three, dated 2026-11-14) — see
  `KNOWN_ISSUES.md` / `staging/_audit/mekanism.md` §F. These are evidence of the earlier P0 crashes, not the
  current smoke.
- **Phase naming caveat:** `BUILD_AND_DEPLOY.md` calls the asset linter "(Phase 5 step 7)"; `STATE.md`'s
  phase progression stops at Phase 4 — **not reconciled** (`staging/_audit/mekanism.md` §Q).

## Regression tests

- `NOT STATED`. No regression-test suite is documented for Mekanism. The only automated checks available now
  are, per `TEST_MATRIX.md` → "Automated checks available now": smoke test / reobf / jar scan. (The asset-lint
  line in that section is stale — `CONFLICT-067`.)

## Known testing gaps

- **No agent-run client test** exists anywhere in the corpus; all client/visual claims are `USER-ATTESTED`.
  (`staging/00_DOCUMENTATION_INVENTORY.md` §3, §0.2)
- **25 `TEST_MATRIX.md` rows `TODO`** (A6, A9–A23, A25–A31); A8 `N/A` — correctness of those subsystems is
  **not established** (`staging/_audit/mekanism.md` §H, §O).
- **No smoke-test PASS/FAIL artifact** in `PORTING/evidence/`; the `Done (2.200s)!` claim is cited to a log
  outside the audited set (`staging/_audit/mekanism.md` §J).
- **Asset-linter run is unverifiable** as documented: `TEST_MATRIX.md` says "not yet written"; `BUILD_AND_DEPLOY.md`
  and FIX-6 say it ran clean ("0 missing (372 JSON files)") — `CONFLICT-067` (not resolved).
- **A24 command coverage is partial:** the smoke only drives `mk`/`mk help`/`mk debug`/`time query gametime`;
  full command coverage is not evidenced (`staging/_audit/mekanism.md` §O).
- **Release-artifact Prism test not done:** `PORTING_STATUS.md` → "Not started" ("Release-artifact test in a
  real non-dev Prism install (after deploy)"). Deployed-artifact identity is additionally uncertain
  (`CONFLICT-074`; cross-mod `C15`).
- **`MekanismAll-*.jar` provenance gap:** crash reports load the combined dev jar that `BUILD_AND_DEPLOY.md`
  says is "not deployed" (`CONFLICT-074`).
- **SAVE COMPAT untested:** `ASSUMPTIONS.md` "SAVE COMPAT" asserts no requirement to load 1.7.10 worlds with no
  test cited (`staging/_audit/mekanism.md` §O).
- **Assumption 4 unverified:** "Upstream 1.8.9 shares the same bugs … checked against GitHub `1.8.9` branch" —
  no evidence artifact cited (`staging/_audit/mekanism.md` §O).

> Cross-reference: `docs/core/VALIDATION_AND_TESTING.md` (verification taxonomy and the deploy-before-smoke
> ritual `R-E1`/`R-E2`); `staging/06_UNRESOLVED_QUESTIONS.md` (`UQ-BUILD-12`, `UQ-NET-3`, `UQ-NET-5`).
