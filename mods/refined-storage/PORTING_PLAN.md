# PORTING_PLAN — Refined Storage (Tree A)

> Milestones below are transcribed from the documented checklist (`PORTING_STATUS.md`) and per-milestone blocks (`PORTING_LOG.md`) via audit §C, §D. This plan is retrospective (the docs claim the work finished); it is recorded, not re-derived.

## Porting milestones
| ID | Milestone (as documented) | Documented result | Verification |
|---|---|---|---|
| M00 | Build GREEN / artifact verified | done | `BUILD_VERIFIED` (audit §D) |
| M01 | Foundation + simple blocks/items | done; flat-item hand-transform fix | `USER_ATTESTED` ("user-tested PASS") |
| M02 | Network foundation (`api/*` 17 files, `tile/config/*`, vendored RF) | done | `USER_ATTESTED` ("user smoke PASS") |
| M03 | Controller network core (slaves/controller/grid/relay, backend, containers, 4 messages) | build GREEN, deployed | gameplay `UNVERIFIED` ("gameplay test pending") |
| M04 | Cable + crafter/transmitter blocks | build GREEN, deployed; missing CABLE registration fixed | gameplay `UNVERIFIED` |
| M05 | Grid behavior + 7 messages + Grid GUI | done | `USER_ATTESTED` ("user-tested") |
| M06 | Remaining 11 machines + items + solderer registry + 13 GUIs + full `GuiHandler` | build GREEN, deployed | gameplay `UNVERIFIED` |
| M07 | JEI support | build GREEN offline | gameplay `UNVERIFIED` |
| M08 | `ProcessingPatternEncoder` + final regression / parity audit | done | `USER_ATTESTED` ("user-verified") |
| M09 | Storage Drawers compat (vendored API, `DrawerStorage`, restored branches) | build GREEN, deployed | gameplay `UNVERIFIED` |
| M10 | 1.2.x monitor rework + crafting preview | build GREEN, deployed | gameplay `UNVERIFIED` |

## Dependencies between milestones
- M01 (foundation) precedes M02–M10.
- M02 (network foundation / `api/*` / RF vendored) precedes M03 (controller core) and all machines.
- M03 precedes M04 (cable/crafter/transmitter) and M05 (grid behavior + messages).
- M05 precedes M06 (remaining machines + GUIs; message total).
- M08 (parity audit) depends on M01–M07.
- JEI (M07) and Storage Drawers (M09) were initially dropped then reversed per user (audit §I, §P.2). M09 depends on the vendored Storage Drawers API.
- Exact dependency edges beyond these are NOT STATED; the docs present a linear M00→M10 order.

## Required investigations (unresolved API/behaviour questions)
Cited from `PORTING_LOG.md` `## Incompatibility register` and `staging/06_UNRESOLVED_QUESTIONS.md` (audit §H, §O.10):
- Register items 2, 3, 5, 7 are marked "pending"/"verify per-feature" with no recorded resolution — e.g. `BlockPistonBase.getFacingFromEntity`, `InventoryHelper.spawnItemStack`, `SPacketUpdateTileEntity` packet names (`## Incompatibility register` item 7; `## M01` remap `spawnItemStack → Block.spawnAsEntity`).
- Packet/message count 17 vs 19 (`UQ-BUILD-5`; audit §P.1) — requires a `jar tf` inventory count of the built artifact.
- RF/cofh classpath collision question shared with Tree B (`UQ-BUILD-6`) — Tree A calls the collision unfounded; Tree B proved `setCapacity(int)` removal. Do not resolve here (see Tree B `STATUS.md` / `staging/07`).
- Gameplay verification of M03/M04/M06/M07/M09/M10 (audit §O.1, `staging/06` investigation item 4).

## Implementation scope (in / out of scope; exclusions)
- In scope: 20 blocks, 10 items, 18 TEs, messages, 17 GUI IDs, JEI, Storage Drawers (per `PORTING_STATUS.md`).
- Out of scope (excluded per user): MFR `DeepStorageUnit` only (`DeepStorageUnitStorage`); source class `ContainerDummy` omitted as "verified unreferenced" (audit §B, §E; `COMPAT-003`).
- RF API 1.8 is embedded rather than dropped (`ENERGY-008`).
- No fluids in scope (source has none) (audit §K.33).
