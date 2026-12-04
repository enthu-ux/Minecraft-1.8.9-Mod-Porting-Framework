# PORTING_PLAN — BuildCraft

Source of record: audit `staging\_audit\buildcraft.md` §C/§D/§E/§H/§I and the port plan `BuildCraft porting\BuildCraft-1.8.9\PORTING\PORT_PLAN.md`; supporting `staging\06_UNRESOLVED_QUESTIONS.md`, `staging\05_REJECTED_APPROACHES.md`. Nothing is marked final (slices 13/14 were deployed after the stale `FINAL_REPORT.md` — audit §Q).

## Porting milestones
The port followed a phase/slice plan (Phases 0–8 plus post-release slices). All phases and slices 1–12 (with 8a–8c and 9a–9h sub-slices) are reported CLOSED; the audit's executive summary states "17 slices reported CLOSED/CLIENT-VERIFIED (1–12, 8a–8c, 9a–9h)" (audit Executive Summary; §C/§D).

| Phase | Milestone(s) | Status (doc-claimed) | Evidence |
|---|---|---|---|
| 0 | Scaffold and documentation (all five checkboxes `[x]`) | CLOSED | `PORT_PLAN.md` Phase 0; audit §D |
| 1 | Core foundation and items (slice 1) | accepted 2026-10-25 | `PORT_PLAN.md`; audit §C/§D |
| 2 | Core systems (slices 2–6) | accepted 2026-10-25/26 | `PORT_PLAN.md`; audit §C/§D |
| 3 | Energy (slice 7; 8a–8c; leftovers closed in 9g/9h and 12) | complete / client-verified | `PORT_PLAN.md`; audit §C/§D |
| 4 | Transport (9a–9h) | all `[x]` | `PORT_PLAN.md`; audit §C/§D |
| 5 | Factory (slice 12); dead Builder/Architect/Library content dropped | `[x]` / dropped | `PORT_PLAN.md`; audit §D/§I |
| 6 | Builders (slice 11) | `[x]` / client-verified 2026-11-12 | `PORT_PLAN.md`; audit §C |
| 7 | Silicon (slice 10) | `[x]` / client-verified 2026-11-11 | `PORT_PLAN.md`; audit §C |
| 8 | Integration and Release | CLOSED / CLIENT-VERIFIED (user, 2026-11-13) | `FINAL_REPORT.md`; `TEST_MATRIX.md` "Phase 8"; audit §D |
| post-release | slice 13 — LogisticsPipes receive filter (`IPipeReceiveFilter`) | DEPLOYED 2026-11-15 (still OPEN/DEFERRED in `TEST_MATRIX.md`/`PORT_PLAN.md`) | `SLICE13_LP_HOOK_INVESTIGATION.md`; `STATE.md`; audit §C/§E/§P |
| post-release | slice 14 — addon pipe sprite provider + `IFullBlockPipe` full-block pipe hook | DEPLOYED 2026-11-15 (no `TEST_MATRIX.md` rows) | `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md`; `STATE.md`; audit §C/§E |

Sub-slice detail (audit §C): 8a Tank, 8b Pump, 8c Refinery; 9a transport framework + item pipes, 9b remaining item pipes, 9c liquid pipes, 9d power pipes, 9e wires + gates + gate GUI, 9f plugs + cobblestone structure pipes, 9g/9h transport triggers/actions + assembly recipes and transport blueprints.

## Dependencies between milestones
- **Slice-gated process:** each slice compiles offline, passes a start/end `runServer` smoke, produces a `reobfJar`, and stops for user client testing (`PORT_PLAN.md` intro; `HANDOFF.md` "Hard constraints"; audit §I).
- **Transport 9g/9h → Silicon/Builders:** the transport triggers/actions + assembly recipes depend on the Silicon/Builders framework. `FEATURE_LEDGER.md` "Module Backlog" states "9g/9h are BLOCKED on Silicon/Builders" and `SLICE9_TRANSPORT_INVESTIGATION.md` marks 9h BLOCKED on the Builders blueprint framework, while `STATE.md` reports 9g/9h COMPLETE at faithful-port scope (`evidence/slice9gh_closure.txt`) — see Contradictions (not resolved).
- **Builders → Factory:** `BuildCraft|Builders` requires `BuildCraft|Factory` (`TileFiller extends factory.TileMachine`) (`FINAL_REPORT.md` deviation 9; `SLICE11...`; audit §I).
- **Phase 3 leftovers → 9g/9h and 12:** tank/refinery recipes closed in slice 12 (`PORT_PLAN.md` Phase 3; audit §D).
- **Slice 13 → LogisticsPipes:** deploy + client test "held until LogisticsPipes Phase E" (`PORT_PLAN.md` post-release; audit §B/§E).

## Required investigations (unresolved API/behaviour questions)
- **Slice 7 engine risks (14 items)** — fuel still/flow art derivation, nested-engine sync timing, `EnumFacing` null before first sync, legacy fluid NBT approximation, GUI fluid buffering (`SLICE7_ENGINE_INVESTIGATION.md` "12. Risks and Open Questions"; audit §H.2).
- **Slice 9 transport risks:** pipe identity across restarts, wooden-source state, TESR performance, item rendering (`SLICE9_TRANSPORT_INVESTIGATION.md` "Risks / open questions"; audit §H.2).
- **Slice 9e wire/gate rendering** (highest risk), gate GUI, item subtypes (`SLICE9E_GATES_INVESTIGATION.md` "Risks"; audit §H.2).
- **Legacy fluid NBT read** via `FluidRegistry.getFluid(id)` is documented as "a best effort"/approximation (`SLICE7...` risk 4 / outcome; audit §O) — open.
- **Assumption-register items needing confirmation:** A21 `getPacketFrom` reuse safety; A30 `GlStateManager` equivalence to raw `GL11`; A31 `RenderEnergyLaser.displayStage` advances per render pass, not tick; A16 verification by user report only (`ASSUMPTIONS.md`; audit §H.1/§O).
- **Slice 9d power-overload state** "was not exercised server-side" (`SLICE9D...` "Implementation result"; audit §F.3).
- **LP claim level:** the LogisticsPipes tree is plan/verification-only, so LP-hook statements are documentation-level, not BUILD_VERIFIED for LP itself (`staging\extractions\07_tileentity_worlddata.md` TE-007 limitations; `staging\06_UNRESOLVED_QUESTIONS.md`).
- **General unresolved** (referenced, not owned by BuildCraft): `ModelBlock.Deserializer` exact class name across ports; duplicate-lang-key defect detail; whether the framework should expose a shared unloaded-chunk guard for BFS (`staging\06_UNRESOLVED_QUESTIONS.md` lines 144–149, 501; `staging\extractions\10_gui_containers.md` GUI-009 open questions).

## Implementation scope (in / out of scope; exclusions)
**In scope:** a faithful behaviour port — preserve architecture, mechanics, balance, recipes, state and NBT; make the smallest 1.8.9 adaptation (`FINAL_REPORT.md` "1. Summary"; `STATE.md` "Objective"; audit §I).

**Explicitly out of scope / dropped** (`FINAL_REPORT.md` "6. Intentionally dropped"; `PORT_PLAN.md` Phase 5; audit §I/§K.4):
- **Facades** — dropped.
- **Dead Builders "consumer" content** — Builder, Architect, Blueprint Library / Blueprint item; unobtainable in 1.5.2 (commented-out creative tabs/recipes/`TileBuilder` building) (`evidence/slice9gh_closure.txt`).
- **Pollution** — dropped.
- The `FINAL_REPORT.md` claim "No other 1.5.2 feature is dropped" is **stale** relative to slices 13/14 and the slice-14 drop-filter delta (audit §Q).

**Accepted residual delta (documented, not fixed):** 1.5.2's drop filter for `LogisticsBlockGenericPipe` (`getDrops` refuses automated removal) is not restored (`SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` "Known remaining delta (documented, not fixed)"; audit §E).

**Excluded verification:** no automated client regression — client visuals are verified by the user, not by an automated `runClient` (prohibited) (`FINAL_REPORT.md` "8. Known issues"; audit §E/§J).

**Constraints:** no `gradlew clean` (generated sources preserved) (`PORT_PLAN.md`; `BUILD-008`; audit §J); `runClient`/`setupDecompWorkspace` forbidden/restricted (`HANDOFF.md` "Hard constraints").
