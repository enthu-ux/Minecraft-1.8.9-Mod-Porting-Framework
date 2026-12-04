# PORTING_PLAN — Baubles
## Porting milestones
As documented in `baubles/Baubles 1.8.9/PORTING_LOG.md` and `PORTING_STATUS.md` (and summarised in `staging/_audit/baubles-friendlychests.md` §D/§E):
- M1 — Scaffold + core API (`baubles/api/*`): "DONE (build GREEN, awaiting user approval)"; committed `b6f995a`, "Approved".
- M2 — Server core: "DONE (build GREEN, awaiting user test + approval)"; committed with M3a as `a9a34e9`; "Approved (equip + haste user-tested)".
- M3a — Item visuals (ring name + model + held size): "AWAITING USER TEST"; `PORTING_STATUS.md` marks "Approved".
- M3b — Client (keybind, tooltip, GUI, button, render layer): "AWAITING USER TEST"; `PORTING_STATUS.md` marks "Approved".
- Docs — PORTING_LOG/ARCHITECTURE/FEATURES/RENDERING/DEPENDENCIES: "Committed as M3b batch — PORT DONE" (`PORTING_STATUS.md`).
- Later milestones regrouped in `PORTING_LOG.md` §"Remaining": M3 client; M4 ItemRing model + textures + lang assets; M5 full gameplay/save-load/client-server verification, final docs, deploy. This list is superseded by the later M3a/M3b sections and by `PORTING_STATUS.md` (CONFLICT-015).

## Dependencies between milestones
- M1 (core API) precedes M2 (server core); M2 precedes M3a/M3b.
- M3b client work depends on M3a item visuals and the M1/M2 network + container.
- The 8th slot depends on the user's separate offhand-backport project (external; not part of this tree).

## Required investigations (unresolved API/behaviour questions)
- Nested `AttachCapabilitiesEvent.Item` asymmetry: `PORTING_LOG.md` §M2 fix 2 says the exact Item-vs-Entity mechanism is "unresolved" (`REG-012`/`ITEM-009`; `staging/06_UNRESOLVED_QUESTIONS.md` UQ-REG-4). No proof artifact.
- Dedicated-server runtime path: only an integrated-server load is asserted (`FEATURES.md` end note), not a real dedicated server (`staging/00_DOCUMENTATION_INVENTORY.md` §3).
- Clone-on-death/dimension and slot sync are "code-verified"; not runtime-tested (`FEATURES.md` rows; §O).

## Implementation scope (in / out of scope; exclusions)
- In scope: 8 bauble slots (user-directed temporary deviation), player capability storage, `/baubles` command, ItemRing, GUI + toggle button, render layer, keybind (B), model bind.
- Accepted losses / out of scope: equip/unequip sounds stay SILENT (no 1.8.9 `ITEM_ARMOR_EQUIP_DIAMOND`); binding-curse armor lock dropped (no curses); offhand/shield slot dropped (no offhand on 1.8.9) (`FEATURES.md`; `PORTING_LOG.md`; `ARCHITECTURE.md`).
- No coremod/AT/FMLAT; default ForgeGradle manifest (`DEPENDENCIES.md` §Not required; `PORTING_STATUS.md`).

> Contradictions are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.2 (CONFLICT-010…015) and are not resolved here.
