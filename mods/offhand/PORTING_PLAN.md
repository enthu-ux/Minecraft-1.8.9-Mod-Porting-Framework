# PORTING_PLAN — Offhand Backport

## Porting milestones

Milestones as documented in `offhand/PORTING_STATUS.md` §Milestones and `offhand/PORTING_LOG.md` (audit §B/§D/§E). Status vocabulary per `docs/core/PORTING_WORKFLOW.md` §4.

| ID | Milestone | Documented state | Evidence / records |
|---|---|---|---|
| M0 | SCOPE LOCK (slot-first, mixin, shield deferred, FG 2.1, published MixinBooter) | `[x]` | audit §D |
| M1 | SCAFFOLD (committed `007a6d0`) | `[x]` | audit §D |
| M2 | SLOT + PERSISTENCE | log "committed as bd646e5"; status doc "awaiting commit approval" (CONFLICT-076) | `ITEM-001`/`002`/`003`/`004`; audit §D/§J |
| M3 | SWAP KEY | log "M3 committed as e7a0368"; status doc "awaiting final smoke" | audit §D/§G/§J |
| M4 | INVENTORY GUI SLOT + 1.9 crafting layout | log "M4 COMMITTED on user approval (2026-09-27)"; status doc "awaiting compact gameplay round" | `ITEM-005`; `GUI-007`; audit §D/§J |
| M5 | RENDERING | **in progress**, mid-tuning (jar `A3C4A613`; later tune batch probe `BC0A25C1`) | `ITEM-006`; audit §E/§F/§J |
| M6 | SYNC (vanilla desc NBT / packets as needed) | `[ ]` not started | audit §E; `staging/03` §B.4 |

Deferred (not milestones but tracked in `offhand/FEATURES.md` §Deferred, audit §E): shield item/blocking/slot icon; creative-inventory offhand; `hasItemStack`/`clearMatchingItems`/`storeItemStack` offhand coverage; unified index space (`getSizeInventory` 41); offhand pickup animation in `decrementAnimations`; first/third-person rendering parity; remaining sync hardening.

## Dependencies between milestones

- M1 depends on M0 (toolchain + MixinBooter wiring; `MIXIN-001`/`MIXIN-007`).
- M2 (storage + NBT + lifecycle) underpins M3 (swap operates on the stored offhand) and M4 (GUI slot exposes it). (`ITEM-001`–`004`)
- M4 depends on the superclass-exposure fix (`MixinContainer` + `OffhandContainerAccess`) and the layout port (`GUI-007`/`MIXIN-004`).
- M5 rendering depends on M4 (GUI/HUD) and M2 (items to render); first-person parity remains open.
- M6 (sync) is independent of the local visuals but required for remote players; statuses note "remote players pending M6 sync". (audit §E)

## Required investigations (unresolved API/behaviour questions)

- **First-person offhand placement** — "too high/flat vs 1.9"; first person "rewritten camera-attached (TAIL + FIXED, no vanilla hand chain, no arm mesh — logged deviations)". Root cause not established. (`ITEM-006`; `staging/06_UNRESOLVED_QUESTIONS.md` UQ-ITEM-2)
- **`copyInventory` clone on death/dimension** — accepted on code-equivalence to 1.9 primary source; direct runtime line pending. (`ITEM-004`; UQ-ITEM-3)
- **Offhand `storeItemStack` pickup-merge** — explicitly deferred; no test (`ITEM-007`; UQ-ITEM-4).
- **GUI texture-override pixel description** — contradiction: 18×18 block at (76,61) vs full (75,7)-(170,78). (`ITEM-005`; UQ-ITEM-5; CONFLICT-081)
- **Refmap requirement correctness** — "refmap entry is load-bearing" vs "refmap deleted entirely" (`MIXIN-002`/`003`; CONFLICT-083).
- **Whether mixin code exists** — `PORTING_STATUS.md` "No mixin code yet" vs log "all 6 mixins apply" (CONFLICT-077).
- **Whether 1.9 authority was inspected** — status "not yet inspected locally" vs log "1.9 AUTHORITY OBTAINED" (CONFLICT-078).
- **Which Mixin/CleanMix versions accept which refmap format** (`MIXIN-002`/`003`; UQ-MIXIN-2).
- **Why a mixin must never extend its own target** — empirical; mechanism not documented (`MIXIN-005`; UQ-MIXIN-1).
- **Mixin package-ownership mechanism** — observed `IllegalClassLoadError`; cause inferred (`MIXIN-006`; UQ-MIXIN-7).

## Implementation scope (in / out of scope; exclusions)

**In scope (M0 scope lock):** offhand slot, NBT persistence, swap key, inventory GUI slot, rendering. ("minimal slot first … Full dual use/attack deferred", `offhand/PORTING_STATUS.md` §Scope lock.)

**Out of scope / deferred:** full dual use/attack; shield item/blocking/slot icon; creative-inventory offhand; unified 1.9 index space (blocked by `ContainerPlayer` armor math `getSizeInventory()-1-k`, `ITEM-002`); commands/stats/pickup-merge offhand coverage; pickup animation; remote-player sync until M6.

**Exclusions:** MixinBooter is never built or bundled (`MIXIN-001`); the mod is documented as private, not for distribution (`RENDERING.md` §M4). The implementation work itself is **not** performed by this documentation pass — all source is read-only.
