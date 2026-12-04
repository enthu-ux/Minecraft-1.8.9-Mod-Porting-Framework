# STATUS — DartCraft

> Template: `mods/_TEMPLATE.md`. Populated only from frozen evidence in `staging/`. Status and
> verification are kept separate (⊳ `docs/core/VALIDATION_AND_TESTING.md`). Contradictions are
> referenced, never resolved (⊳ `staging/07_DOCUMENTATION_CONFLICTS.md`).

- **Original Minecraft version:** 1.5.2 (audit §B; `MILESTONES.md` title)
- **Target Minecraft version:** 1.8.9 (audit §B; `HANDOFF.md` §2)
- **Upstream source version:** DartCraft `Beta 0.1.20` (`reference/PROVENANCE.md` body; `bluedart/DartCraft.java:23-36`)
- **Source location (path/jar/commit):** `DartCraft-1.8.9\` (working tree; decompiled 1.5.2 reference under `DartCraft-1.8.9/reference/decompiled-1.5.2-mods-Dartcraft\`). Test jar name `DartCraft-1.8.9-0.1.20-1.8.9.jar` (`HANDOFF.md` §2). Git branch `master` (`PORTING_STATUS.md`). Exact commit/HEAD `NOT STATED`.
- **Target baseline:** MC 1.8.9 / Forge 11.15.1.2318 / stable_22 / JDK 8 / FG 2.1 / Gradle 2.7 (`HANDOFF.md` §2; `BUILD-001`)
- **Current port status (as documented):** Fragmented; no single canonical status line. `PORTING_STATUS.md` §"Where we are" claims "M01–M07: DONE"; M08+M09+M10 committed with "NO `milestone` markers"; M08 machine-render polish in progress; M12 Phase B (compat) started 2026-12-03. The claim is contradicted by `TESTING.md` (⊳ conflict below).
- **Documented milestone/phase:** M12 Phase B (compat + hardening + audit) — "started 2026-12-03 with BuildCraft" (`PORTING_STATUS.md` §"Files currently being modified"; `HANDOFF.md` §1). A concurrent "CURRENT (2026-10-04, M08 machine-render polish — UNCOMMITTED)" block also exists (`HANDOFF.md` §1). Both appear in the docs; not reconciled.
- **Completed milestones (as documented):**
  - M01 — Bootstrap & wrench: `[DONE, milestone 01 committed]` (`MILESTONES.md`)
  - M02 — Item models, TileBox renderer, sounds baseline: `[DONE, milestone 02 committed]` (`MILESTONES.md`); user PASS (`TESTING.md` M02, jar `7F4FFBBD`)
  - M03 — Networking: `[DONE, milestone 03 committed]` (`MILESTONES.md`); `TESTING.md` says "AWAITING user retest"
  - M04 — Upgrade core & shared utils: no status marker in `MILESTONES.md`; `TESTING.md` M04 PASS (jar `33E2FF64`, user "everything behave as before")
  - M08+M09+M10 — committed as `port:` (`a5c51a3`, jar `94A19B6E` hash-matched) + `docs:` (`d70a844`), "NO `milestone` markers" (`PORTING_STATUS.md`)
  - M12 Phase A — `[Phase A DONE 2026-12-03]` (`MILESTONES.md`)
- **Current milestone:** M12 Phase B (per `PORTING_STATUS.md`/`HANDOFF.md`); M08 machine-render polish also labelled CURRENT (`HANDOFF.md` §1) — unresolved which is authoritative.
- **Remaining work:**
  - M05 — Blocks & worldgen: "AWAITING retest" (`TESTING.md`); prior build `93821AF9` FAIL
  - M06 — Tools, rods & transmutations: "AWAITING user test"; full matrix untested ("bugs expected, fix on report")
  - M07 — Armor, flight & movement: "AWAITING user test"; server smoke PASS only
  - M08+M09+M10 — batch "AWAITING user test" (server smoke PASS)
  - M08 machine render / GUI-tab verdicts on `0AAC9E5D` AND `F935907D`: PENDING (`HANDOFF.md` §1)
  - M11 — transport pipes: verdict only, no code (see below); `SOURCE_MAP.md` marks it "UNBLOCKED 2026-12-03" but no code
  - M12 — rest of `Config` keys; remaining 12 `integration/*` compat modules; JEI plugin (Phase B3); `ForceFarmable`; Railcraft holders; parity audit; regression sweep (`SOURCE_MAP.md` M12; `M12_FEASIBILITY.md`)
- **Known blockers:** `KNOWN_ISSUES.md` Open #4 (NEI→JEI/M12), #5 (pipe backend DEFER), #6 (power APIs PARTIAL — BC MJ done, IC2 EU / Thaum / Forestry still open), #7 (shimmer ~95%), #8 (machine-render fidelity), #9 (infuser push fix on `DBF76D15`, verdict pending). Inert stubs: engine power output (M11/M12), drill/saw EU (M12), charge I/O (M12), forestry/IC2/Thaum branches (M12), full Config (interim defaults live) (`PORTING_STATUS.md` §"Where we are").
- **Verification level of the above:** `CONTESTED` (`staging/00_DOCUMENTATION_INVENTORY.md` §1.1/§3). Per-claim the strongest labels are `BUILD_VERIFIED` (clean builds), `SERVER_VERIFIED` (server smokes), and `USER_ATTESTED` (client quotes); many status lines are `ASSERTED` only. No agent-run client test exists in the corpus (`staging/extractions/00_INDEX.md` §5). Labels per `docs/core/VALIDATION_AND_TESTING.md`.
- **Evidence summary (paths/record IDs):** `staging/_audit/dartcraft.md` §B/§C/§D/§E/§P; `DartCraft-1.8.9/docs/{PORTING_STATUS,HANDOFF,MILESTONES,TESTING,KNOWN_ISSUES,SOURCE_MAP}.md`; records `BUILD-009`, `TE-017`, `GUI-004`, `NET-008`, `COMPAT-005/006`.
- **Last updated (from source docs):** content reaches **2026-12-03** (`PORTING_STATUS.md` §"What has been tested"; `HANDOFF.md` §1); the `PORTING_STATUS.md` "Where we are" header is dated **2026-10-04** (stale — ⊳ `07` CONFLICT-033).
- **Contradictions in status (link conflicts):** `staging/07_DOCUMENTATION_CONFLICTS.md` **CONFLICT-022 … CONFLICT-034** (DartCraft section). Key ones: M01–M07 "DONE" vs `TESTING.md` "AWAITING" (CONFLICT-026); infuser "no bug found" vs re-opened/fixed (CONFLICT-027); BC absent vs present (CONFLICT-028/029); M11 deferral vs `SOURCE_MAP.md` "UNBLOCKED" (⊳ §E). Also `staging/06_UNRESOLVED_QUESTIONS.md` UQ-GUI-2 (final verdict on `F935907D`).
