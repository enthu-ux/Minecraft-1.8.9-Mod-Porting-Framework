# PORTING_PLAN — OpenBlocks
## Porting milestones
Feature-by-feature milestones, newest at the end of `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md` (103 dated `##` entries); `FEATURES.md` splits into `## IN PROGRESS`, `## COMPLETED`, `## NOT STARTED`, `## BLOCKED` (`staging/_audit/openblocks.md` §D/§E):
- 2026-09-11 — docs set created + feature inventory; scaffold phase.
- 2026-09-12 — lib-wiring decision (no lib port; per-feature local equivalents); Hang Glider, Tank, XP Drain+Shower, Auto Enchantment Table, Auto Anvil, Vacuum Hopper COMPLETED.
- 2026-09-13 — Fan, Last Stand, Elevator (basic) COMPLETED.
- 2026-09-19 — Sponge + Sponge On A Stick; Slimalyzer + JEI tab shift COMPLETED/VERIFIED; creative tab icon changed to hang glider.
- 2026-10-29 — GUI background darkening fix built + deployed (#8).
- No active feature (`FEATURES.md` `## IN PROGRESS` = none).

## Dependencies between milestones
- Scaffold (ForgeGradle 2.1 / MC 1.8.9 / Java 8) precedes all feature work; created with the first feature port (Hang Glider) (`KNOWN_ISSUES.md` #2; CONFLICT-093).
- Lib consumption model decided before feature ports (no lib port) (`KNOWN_ISSUES.md` #1; CONFLICT-092).
- Supporting `openmods.*` local stack (GUI/sync/inventory/RPC) introduced with Auto Enchantment Table and reused by later container/TE features (`staging/_audit/openblocks.md` §C).
- JEI tab shift is a 1.8.9-targeted addition, not a source port (`ARCHITECTURE.md` §JEI).

## Required investigations (unresolved API/behaviour questions)
- Fan first render-path root cause "NEVER isolated" — detached blades / fixed facing (`staging/06_UNRESOLVED_QUESTIONS.md` UQ-RENDER-6; `RENDER-007`).
- Hang Glider survival hand-hiding "exact mechanism unproven; not chased further" (CONFLICT-102; `staging/_audit/openblocks.md` §H).
- Tank empty-drop cause "unknown statically" (fix is a stash workaround) (`TE-011`; UQ-TE-9).
- Item-model first-probe file-lookup failure: `#inventory` theory is REJECTED; first-probe cause remains `NOT STATED` (`MODEL-024`; `staging/06_UNRESOLVED_QUESTIONS.md` UQ-MODEL-1).
- Build-vs-runtime Forge version: build 1722 vs runtime 2318 (CONFLICT-101).
- KNOWN_ISSUES #8 (GUI darkening) not user-verified; Auto Anvil texture color-bleed "awaiting retest".

## Implementation scope (in / out of scope; exclusions)
- In scope: 12 completed features + the local `openmods.*` GUI/sync/inventory/RPC equivalents; JEI tab-overlap compat (1.8.9-targeted).
- Out of scope / not started: 29 blocks + ~30 items + cross-cutting systems (`FEATURES.md` `## NOT STARTED`).
- Standing constraint (PERMANENT, 2026-09-11): "The historical OpenBlocks/OpenModsLib 1.8 branches must NOT be consulted or used… This project is a faithful port FROM the 1.12.2 source." — with one listed exception: Fan rendering taken from OpenBlocks 1.8.X (user-authorized) (`ARCHITECTURE.md` §Standing constraints / §Fan; CONFLICT-099).
- `FEATURES.md` `## BLOCKED` = none.

> Contradictions are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.13 (CONFLICT-092…102, 171) and are not resolved here.
