# STATUS — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> **Not complete.** Phases 2 and 4 are in progress; only slices 1–3 are built/server-verified.
> The class ledger is **43/547 `SERVER-VERIFIED`, 504 `NOT-STARTED`** (`staging/_audit/lp-tinkers-ae1.md` §C; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §2).

- Original Minecraft version: **MC 1.6.4** (source jar reports `rv14.finale3`; `mcmod.info` stale at `1.6.2`) — `ASSUMPTIONS.md` §Mission parameters (line 13).
- Target Minecraft version: **MC 1.7.10** / Forge **10.13.4.1614** / MCP `stable_12` / JDK 8 — `ASSUMPTIONS.md` (line 16). **Not a 1.8.9 port** (this dir is reference-only for the 1.8.9 framework; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.2).
- Upstream source version: a **decompiled 1.6.4 jar tree**, **547 Java files**; **7,511 SRG token replacements** — `ASSUMPTIONS.md` (line 15); `PORTING_LOG.md` (lines 7–17).
- Source location (path/jar/commit): `...\ae1\ae1 decompiled` — "compiled-jar decompilation only; no original sources" (`ASSUMPTIONS.md` line 15). Port docs under `ae1\port-1.7.10\PORTING\`.
- Target baseline: **documented deviation** from the framework baseline — target is 1.7.10 / Forge 10.13.4.1614 / `stable_12`, **not** 1.8.9 / 2318 / `stable_22` (`docs/core/TARGET_ENVIRONMENT.md` §6; `staging/04` §2).
- Current port status (as documented): Phases 0/1/3 **PASSED**; Phase 2 **IN PROGRESS**; Phase 4 **IN PROGRESS**; Phases 5–7 **not started** (`STATE.md` §Phase gate table, lines 10–14). Slices 1–3 built; slice 3 "deployed, server-verified" (`STATE.md` §Slice 3).
- Documented milestone/phase: 9-slice plan (`PORT_PLAN.md`); slices 1–3 done, **slices 4–9 not started** (`PORT_PLAN.md` lines 55–123; `FINAL_REPORT.md` lines 24–28).
- Completed milestones: Phase 0 preflight PASSED (offline toolchain; build green; release jar inspected; deobf baseline; dedicated smoke PASS 2 runs); Phase 1 inventory PASSED (547 classes + 5 resource groups); Phase 3 plan PASSED (draft final, 9 slices); slice 1 scaffold built/deployed; slice 2 code-complete + SERVER-VERIFIED; slice 3 deployed/server-verified (`STATE.md` lines 10–14, 56–92).
- Current milestone: Phase 2 per-slice delta sweep + Phase 4 slice 4 (`STATE.md`; `PORTING_LOG.md` Open).
- Remaining work: slices 4–9; client verification of every slice (user-driven); Phase 2 delta closure; optional integrations (stubbed/deferred); final packaging/report (`PORTING_STATUS.md`; `STATE.md` line 105).
- Known blockers: legal/private-use confirmation; client verification user-driven; `mcmod.info` version mismatch; optional-integration APIs (`STATE.md` §Blockers lines 101–110).
- Verification level of the above: **SERVER_VERIFIED** for slices 1–3 (smoke evidence); **BUILD_VERIFIED** for the scaffold; client rows **WAITING-USER** (no agent client test). Per-ledger: 43 `SERVER-VERIFIED`, 504 `NOT-STARTED`.
- Evidence summary: `ae1\port-1.7.10\PORTING\` (STATE, PORTING_STATUS, PORTING_LOG, TEST_MATRIX, PORT_PLAN, API_DELTA, ARCHITECTURE, ASSUMPTIONS, DEPENDENCIES, RENDERING, FINAL_REPORT); `evidence\*` (phase0_*, slice2_*, slice3_*, clientfix3-2/3-3, smoke-*); records `TE-009`, `NET-003`; audit `staging/_audit/lp-tinkers-ae1.md` Project 3 §A–Q; `staging/00` §1.2 #21; `staging/03` §B.2; `staging/07` §1.20.
- Last updated (from source docs): **NOT STATED** (no explicit header date).
- Contradictions in status (link conflicts, **not resolved**):
  1. **Slice 2–9 status** — `PORTING_STATUS.md` "Not started" vs `STATE.md` slice 2/3 code-complete/server-verified. `staging/07` **CONFLICT-139**.
  2. **Phase 0 smoke status** — `PORTING_STATUS.md` "In progress" vs `STATE.md` "PASSED". `staging/07` **CONFLICT-140**.
  3. **Slice-3 artifact hash** — `STATE.md` `d56e03a7…` vs evidence `d229f08f…` (plus fixes 3-1/3-2/3-3 hashes). `staging/07` **CONFLICT-141**.
  4. **Ledger "stub" terminology** (strategy axis vs status axis). `staging/07` **CONFLICT-142**.
  5. **Known bugs "none" vs recorded crashes.** `staging/07` **CONFLICT-143**.
  6. **State completeness predates fixes 3-2/3-3.** `staging/07` **CONFLICT-144**.
  7. **Source-version naming** — described as "1.7.10 port" but source is 1.6.4. `staging/07` **CONFLICT-137**.
