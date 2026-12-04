# TESTING — IC2 Classic (1.10.2 line)

Source of record: `...\PORTING\TEST_MATRIX.md`, `STATE.md` (§Gate status, §Environment facts), `PORTING_STATUS.md`, `...\scripts\MANUAL_CLIENT_TEST.md`, `...\PORTING\evidence\*`, `AUDIT.md`, and audit `staging\_audit\ic2-classic.md` §J.2. Labels follow `docs\core\VALIDATION_AND_TESTING.md` §2. **Status is reported separately from verification.**

## Build results
- Target/environment fixed: MC 1.8.9 / Forge 11.15.1.2318 / `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`STATE.md` §Mission; `TARGET_ENVIRONMENT.md` §2).
- Phase 0 build evidence: `...\PORTING\evidence\phase0_build.log`.
- Reobf gate: explicit `gradlew reobfJar` + two-direction `javap` (MCP-name **absence** plus a present mapped call; scan twice) (`BUILD-005`/`BUILD-006`).
- Evidence label: `BUILD_VERIFIED`.

## Runtime testing (client/server)
- **Two-sided verification model:** `S` server smoke (`scripts\smoke_server.ps1`), `C` client (user), `A` automated (`TEST_MATRIX.md` §intro).
- **Assistant never `runClient`** (`STATE.md` §Rules of engagement #1). Client results are therefore `USER_ATTESTED`.
- **Post-slice structural audit** (`scripts\audit_port.ps1`) → `audit_decl.txt`/`audit_methods.txt`; every diff triaged FIXED/DEFERRED (`AUDIT.md` §Ritual).
- Results: per-slice gate table (`STATE.md` §Gate status); user confirmations in `...\scripts\MANUAL_CLIENT_TEST.md` (e.g. "Slice L-024a ... CLIENT-VERIFIED").
- **Most recent:** hotfix cycle crops + quantum-boots fall (2026-11-28): "ALL FIXED + CLIENT-VERIFIED" (user: "all good") (`STATE.md` §Last passed gate).

## Dedicated server testing
- Smoke harness pins `level-seed=1` for deterministic FLAT spawn (`STATE.md` §Environment facts).
- Evidence: `...\PORTING\evidence\smoke_server_console.log`, `reloadtest_phase1.log`, `reloadtest_phase2.log`.
- Evidence label: `SERVER_VERIFIED` (boot only — never gameplay; `VALIDATION_AND_TESTING.md` §2).
- Smoke harness reads both the console and `fml-server-latest.log`; whitelists dev-env noise (`PORTING_LOG.md` §P0; `BUILD-017`).

## Regression tests
- **`TEST_MATRIX.md`** — ledger-row verification matrix (per-row `S`/`C`/`A` columns).
- **Conflict (open):** `FEATURES.md` "Rendering core ... done (client-verified)" vs `TEST_MATRIX.md` "L-010 ... todo / L-011 ... todo" (`staging\07` CONFLICT-041). A `todo` row is `UNVERIFIED` (`VALIDATION_AND_TESTING.md` §7).
- Automated asset/structural checks per slice via the audit script (`AUDIT.md` §Ritual).

## Known testing gaps
- Crop black-patch rendering and crop right-click NPE hotfixes: "SERVER-VERIFIED, awaiting client re-test" (`MANUAL_CLIENT_TEST.md`).
- Reactor-chamber hotfix: "Client re-test pending." (`PORTING_STATUS.md`).
- L-024a slice: "SERVER-VERIFIED, awaiting client test."
- Remaining slices not started → no tests: L-024b/c, L-021d…, L-041c, L-031c, MV/HV, personal/trade/teleporters, misc blocks, terraformer, integrations (`FEATURES.md`; `PORTING_STATUS.md`).
- `FINAL_REPORT.md` placeholder → no final sign-off yet.
- Assumption A-14: client UI behaviour can only be verified by the user's in-client test; such rows are marked `UNVERIFIED-CLIENT`.
- The corpus contains **no agent-run client test** (`staging\extractions\00_INDEX.md` §5).

> Testing results describe evidence strength only. Completion is **not** claimed: many slices remain (`STATUS.md`). "Client-verified" in a source doc is `USER_ATTESTED`, not independent verification.
