# DECISIONS — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Binding decisions `D1..D13` in `PORTING_STATUS.md` §15 / `SESSION_HANDOFF.md` §7; rendering decisions in `RENDERING.md`.
> Format: decision | reason | alternatives considered | evidence.

- **D1 — Augments permanently excluded; side-config, redstone control, auto-output restored as always-on base-machine abilities** | scope/user decision | alternatives: port the augment system | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7; `FEATURES.md` §Augments.
- **D3 — Faithful port; original PNGs reused unmodified** | fidelity | alternatives: NOT STATED | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.
- **D4 — CoFH packets replaced by vanilla description NBT + container bars (server→client) and one minimal `SimpleNetworkWrapper` channel `TEPackets` (client→server)** | replace the removed CoFH packet stack | alternatives: NOT STATED | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7; `NET-005`.
- **D5 — lowercase modId/registry names** | 1.8.9 registry names must be lowercase | alternatives: NOT STATED | `PORTING_STATUS.md` §15; `REG-015`.
- **D7 — No `runClient` without explicit user approval** | harness/user constraint | alternatives: NOT STATED | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §4.
- **D8 — Single repo; the `-1.7.10` trees remain pristine** | keep the source trees unmodified | alternatives: edit the sources in place | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.
- **D9 — NEI = machine pages only; JEI = workbench recipes + tab-shift** | avoid duplicate/competing recipe UIs | alternatives: full NEI/JEI parity | `PORTING_STATUS.md` §15.
- **D10 — Exactly two creative tabs, never more** | match upstream layout | alternatives: NOT STATED | `PORTING_STATUS.md` §15.
- **D11/D12 — Cells placed in the Thermal Expansion tab; the cell-frame family deferred** | scope decision | alternatives: port the cell-frame family now | `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §10.
- **D13 — Deploy/test instance is PrismLauncher `instances\1.8.9\` (older `1.8.9(6)` references are stale)** | single verified deploy target | alternatives: keep `1.8.9(6)` | `PORTING_STATUS.md` §15; `staging\07` CONFLICT-125/128.
- **Rendering architecture `R5` (baked two-pass machine), `R5b` (fluid-machine face recipe), `R1` (cell)** | preserve rendering intent on the 1.8.9 chunk/bake pipeline | alternatives: keep the TESR overlay (rejected due to F3+A flicker) | `RENDERING.md`; `ARCHITECTURE.md` §13; `RENDER-021`; `RENDER-012`.
- **Embed the RF 1.8 API ("12 files, embed-permitted")** | Forge Energy does not exist on 1.8.9; the RF API is the energy bridge | alternatives: mod-local energy only | `ARCHITECTURE.md` §13.1; `DEPENDENCIES.md` §1.4/§2; `ENERGY-002`; `ENERGY-008` (LGPLv3, attribution kept).
- **Energy mismatch resolution — two accounts recorded, not resolved** | `PORTING_STATUS.md` §6 records an own `EnergyStorageAdv` subclass; `FIX_SUMMARY.md` records a reflection fallback (`getDeclaredField()`) in `TileMachineBase.applyClientEnergy()` | alternatives: pick one | `staging\07` CONFLICT-126; `ENERGY-005` vs `ENERGY-010`.
- **Energy NBT: restore capacity/level before stored energy** | avoid clamp-on-load data loss | alternatives: NOT STATED | `PORTING_STATUS.md` §6; `ENERGY-006`.
- **Framework process references:** competing-source authority (Thermal A vs B unresolved) `docs\core\SOURCE_AUTHORITY.md` §7; phases/gates `docs\core\PORTING_WORKFLOW.md`; verification taxonomy `docs\core\VALIDATION_AND_TESTING.md` §2.
