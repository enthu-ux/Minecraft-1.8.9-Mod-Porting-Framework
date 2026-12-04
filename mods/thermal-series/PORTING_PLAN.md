# PORTING_PLAN — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Plan sources: `PORTING_STATUS.md`, `SESSION_HANDOFF.md`, `PORTING_LOG.md` (sessions 1–22).

## Porting milestones
- Analysis + persistence + git init + CoFHLib vendored — `PORTING_STATUS.md` §2.
- 1.8.9 scaffold — `PORTING_STATUS.md` §2.
- Pulverizer port + 44/44 server test + user-verified — `PORTING_STATUS.md` §2.
- Frame basic-only (session 6) — `PORTING_STATUS.md` §2.
- Native NEI pulverizer handler — user-verified 2026-09-11 — `PORTING_STATUS.md` §2.
- 13 machines + device family — "ALL COMMITTED + pushed" — `SESSION_HANDOFF.md` header; `FEATURES.md` §Machines/§Devices.
- Energy Cells (sessions 20–22) — "user-verified + committed as 2739ba6" — `PORTING_STATUS.md` §1.
- Dynamo family (5) — "IMPLEMENTED + BUILD + DEPLOYED, pending user test loop" — `PORTING_STATUS.md` §3.
- Machine test results are recorded per machine under `PORTING_STATUS.md` §11.

## Dependencies between milestones
- The Pulverizer was mandated first ("No other feature may begin until the Pulverizer is implemented, tested, visually verified, polished, documented, and committed (user directive)") — `PORTING_STATUS.md` §4; this rule is now **stale** (machines already ported) — `staging\07` CONFLICT-124.
- Broad order (sessions): scaffold → Pulverizer → machines → GUI/NEI → devices → Energy Cells → Dynamos; the exact dependency graph beyond the chronological `PORTING_LOG.md` is **NOT STATED**.
- Cell-frame family explicitly deferred per D12 — `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.

## Required investigations (unresolved API/behaviour questions)
- `FEATURES.md` `[?] NEEDS INVESTIGATION`: Pump, Extender, Workbench-false proxy, ChunkLoader/Lexicon; Miner "appears unregistered/dead in 1.7.10" — audit §H.
- `RENDERING.md` unresolved approach decisions: R4 (halo), R9 (Tank fluid: TESR vs baked-fluid), R13 (schematic trigger UX) — `RENDERING.md`; audit §H.
- `ARCHITECTURE.md` §11/§12 are "PROPOSED, not implemented" — audit §H.
- White-dot shimmer parked as documented-open (prime suspect open environmental/driver-level) — `PORTING_STATUS.md` §5.
- `DEPENDENCIES.md` §1.7: CCL/CCModel path "slated for removal" (not yet done) — audit §Q.
- Which fix resolved the `EnergyStorage.setCapacity` symptom — reflection (`ENERGY-005`) vs `EnergyStorageAdv` (`ENERGY-010`) — **unresolved** (`staging\07` CONFLICT-126; `06_UNRESOLVED_QUESTIONS.md` UQ-ENERGY-2).

## Implementation scope (in / out of scope; exclusions)
- **In scope (implemented as documented):** 13 machines, device family, Energy Cells (5 tiers + Creative), complete Dynamo family (5), GUI framework, NEI handler, schematic system, embedded RF 1.8 API, TF dust/rod shim — `PORTING_STATUS.md` §1–§3/§8.
- **Excluded:** Augments — "`[-]` EXCLUDED: entire system" — `FEATURES.md` §Augments; integrates restored as always-on base-machine abilities (D1). Cell-frame family deferred (D12). Optional integrations null-guarded; CCL path slated for removal.
- **Boundary caveat:** the line between "excluded by design" and "not started" is asserted inconsistently in `FEATURES.md` (DOC-QUALITY; `staging\07`) — not resolved.
- **Framework references:** phases/gates `docs\core\PORTING_WORKFLOW.md`; scope/reuse `docs\core\PORTING_PRINCIPLES.md`; build/verify `docs\core\VALIDATION_AND_TESTING.md`; competing-source policy `docs\core\SOURCE_AUTHORITY.md` §7.
