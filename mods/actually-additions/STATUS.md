# STATUS — Actually Additions

- Original Minecraft version: 1.11.2 (behavioural authority = r110). Evidence: `staging/_audit/actually-additions.md` §B; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §1.
- Target Minecraft version: 1.8.9.
- Upstream source version: 1.11.2 **r110** (declared "behavioural authority"). Evidence: audit §B; `PORTING/ASSUMPTIONS.md` → `## Mission parameters`.
- Source location (path/jar/commit): upstream `actually additions\ActuallyAdditions-1.11.2\`; fork base `actually additions\ActuallyAdditions-1.8.9\` (r26, historically ported from 1.7.10); port docs/evidence `actually additions\PORTING\`. No git commit is stated. Evidence: audit §A.
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / ForgeGradle 2.1 / Gradle 2.7 (matches `docs/core/TARGET_ENVIRONMENT.md` §2; `BUILD-001`).
- Current port status (as documented): M0 baseline documented done ("DONE — awaiting user client test"); M1 slices r28–r31 built/deployed; client tests pending; M1–M9 otherwise not started. Evidence: `PORTING_STATUS.md` lines 5–6; `SLICE.md`; `STATE.md`; `PORTING_LOG.md`; audit §C–§E.
- Documented milestone/phase: `PORT_PLAN.md` milestones M0–M9; `STATE.md` gate table "0/1/2/3 passed · 4 (implementation) not started". `FINAL_REPORT.md` says "Phase 0 complete, M1–M9 pending" (CONFLICT-002).
- Completed milestones: **M0 only** (documented). Audit §D. No other milestone is documented complete.
- Current milestone: **contested** — `PORTING_STATUS.md` line 6 says M1 "not started"; `SLICE.md`/`STATE.md` say "M1 slice 1 … version `1.8.9-r28`". The deployed artifact is r31. See CONFLICT-001 / CONFLICT-008.
- Remaining work: M1 curated backports ("Registry + assets modernization"), M2 core infrastructure parity, M3 tools/items, M4 machine parity part 1, M5 laser network + item logistics, M6 farmer, M7 world (worm, lush caves, villages), M8 booklet/JEI/trials, M9 polish/docs/release. Evidence: `PORT_PLAN.md`; audit §E.
- Known blockers: `PORTING_STATUS.md` §Blocked: "Nothing hard. Three product decisions are pending"; `STATE.md` lists two (the curation list blocking M1; r26 save compat "now a non-issue"). No hard blocker documented. Audit §H; CONFLICT-006.
- Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED / REJECTED): `BUILD_VERIFIED` (build + reobf + jar) and `SERVER_VERIFIED` for the single r27 smoke; **client `UNVERIFIED`**; the overall milestone status is `PARTIALLY_VERIFIED` / `CONTESTED`. Labels per `docs/core/VALIDATION_AND_TESTING.md` §2.
- Evidence summary (paths/record IDs): `staging/_audit/actually-additions.md` (primary); `staging/00` §3; `staging/03` §B.7; `staging/04` §1; `staging/05` (`BUILD-001`, `BUILD-008`, `BUILD-019`, `BUILD-021`, `MODEL-002`, `MODEL-003`, `MODEL-016`, `RENDER-016`); `staging/06` (`UQ-REG-5`, `UQ-WORLDGEN-7`); `staging/07` §1.1; record IDs `ENERGY-002`, `ENERGY-006`, `REG-014`/`TE-014`, `API-004`, `TE-003`, `WORLDGEN-018`.
- Last updated (from source docs): `STATE.md` header "Updated: 2026-11-29 · session 1"; newest `PORTING_LOG.md` entry is `## SLICE 2b` (r31).
- Contradictions in status (link conflicts): `staging/07_DOCUMENTATION_CONFLICTS.md` §1.1 — CONFLICT-001 (M1 not-started vs in-progress), CONFLICT-002 (phase wording), CONFLICT-003 (M0 wording), CONFLICT-004 (missing `smoke-server-last.log`), CONFLICT-005 (naming rename vs REVOKED), CONFLICT-006 (decision count), CONFLICT-007 (save-compat), CONFLICT-008 (version r28 vs r31), CONFLICT-009 (`(BLOCKING)` promise). Recorded, **not resolved**.

References: `docs/core/SOURCE_AUTHORITY.md`, `docs/core/TARGET_ENVIRONMENT.md`, `docs/core/PORTING_WORKFLOW.md`, `docs/core/VALIDATION_AND_TESTING.md`.
