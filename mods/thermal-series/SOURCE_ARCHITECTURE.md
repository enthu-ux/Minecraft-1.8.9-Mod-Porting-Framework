# SOURCE_ARCHITECTURE — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Audit `staging\_audit\thermal-expansion.md`. Distinct from `mods\thermal-expansion-classic\` (1.5.2 upstream).

## Original mod architecture
- Upstream 1.7.10 source: CoFHCore-based Thermal Expansion v1.7.10R4.1.5 (a.k.a. "TE 4.1.5"); mod entry `cofh.thermalexpansion.ThermalExpansion` — `ARCHITECTURE.md` §1.
- CoFHLib `1.7.10R1.2.1` commit `6b24c7d` (vendored) — `DEPENDENCIES.md` §1.1.
- `ARCHITECTURE.md` documents "1.7.10 architecture (as-found) + 1.8.9 Pulverizer port (as-built)"; **§11/§12 are explicitly "PROPOSED, not implemented"** (dependency replacements and the 1.8.9 tile-entity architecture) — `ARCHITECTURE.md`; audit §H/§O.
- 1.8.9 as-built: thirteen machines + device family + complete Dynamo family + Energy Cells; GUI framework (GuiBase/elements/tabs/slots), native NEI pulverizer handler, schematic system, embedded RF 1.8 API, Thermal Foundation dust/rod shim — `PORTING_STATUS.md` §2/§8.

## Important classes and systems
- Mod entry `cofh.thermalexpansion.ThermalExpansion` — `ARCHITECTURE.md` §1.
- Machine rendering: `render/BakedMachineModel` (ISmartBlockModel over `ExtendedBlockState` sideCache, FaceBakery trim quads in the chunk mesh) — `RENDERING.md` §R5; `RENDER-021`.
- Energy: `TileMachineBase` (incl. `applyClientEnergy()`), `EnergyStorageAdv` (decoupled local `EnergyStorage` subclass per `PORTING_STATUS.md` §6) — `FIX_SUMMARY.md` §Files Changed; `PORTING_STATUS.md` §6; `ENERGY-005`/`ENERGY-010`.
- Fluid machines: `TileMachineBase.sendGuiNetworkData` bar map; `TileDeviceBase` capacity/energy lo/hi at indices 1–4 — `NET-005`.
- **13 machines:** Pulverizer, Redstone Furnace, Sawmill, Induction Smelter, Magmatic Crucible, Fluid Transposer, Glacial Precipitator, Igneous Extruder, Aqueous Accumulator, Sequential Assembler, Energetic Infuser, Phytogenic Insolator — `FEATURES.md` §Machines; `PORTING_STATUS.md` §11.
- **Device family:** Activator / Terrain Smasher / Acquisition Apparatus / Nullifier / Item Allocator — `FEATURES.md` §Devices `[✓]`.
- **Dynamo family (5):** Steam, Magmatic, Compression, Reactant, Enervation — `PORTING_STATUS.md` §1; `FEATURES.md` §Dynamos.
- **Energy Cells:** 5 tiers + Creative — `PORTING_STATUS.md` §1/§3.
- GUI framework (`GuiBase`/elements/tabs/slots), NEI pulverizer handler, schematic system — `PORTING_STATUS.md` §2/§8.

## Dependencies (required/optional/embedded; licenses)
- **Embedded / vendored:** CoFHLib `1.7.10R1.2.1` commit `6b24c7d` — `DEPENDENCIES.md` §1.1.
- **Embedded:** RedstoneFlux API 1.8 ("12 files, embed-permitted") under LGPLv3, attribution kept — `ARCHITECTURE.md` §13.1; `DEPENDENCIES.md` §1.4/§2; `ENERGY-008`.
- **Shim:** Thermal Foundation dust/rod shim — `PORTING_STATUS.md` §8.
- **Optional integrations:** null-guarded / reflective; "none needed" — `DEPENDENCIES.md` §1.6/§1.7. CCL/CCModel path is "slated for removal" (not yet implemented) — `DEPENDENCIES.md` §1.7.
- **Mod connectors:** NEI = machine pages only; JEI = workbench recipes + tab-shift (D9) — `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.
- **Licenses:** CoFH "Don't Be a Jerk" license text in the `CoFHCore-1.7.10`/`ThermalExpansion-1.7.10`/`ThermalFoundation-1.7.10` READMEs; CoFHLib LGPLv3; RF API LGPLv3 (attribution kept) — audit §A; `docs\core\SOURCE_AUTHORITY.md` §4.

## Mechanics and data flow
- **Energy (RF):** Forge Energy does not exist on 1.8.9 → RF API 1.8 embedded (`ENERGY-002`); energy NBT restored capacity-first to avoid clamp-on-load loss (`ENERGY-006`); client energy sync via 16-bit bars (`NET-005`).
- **Networking (D4):** CoFH packets replaced by vanilla description NBT + container bars (server→client) and one minimal `SimpleNetworkWrapper` channel `TEPackets` (client→server) — `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.
- **GUI sync (NET-005):** `sendProgressBarUpdate` carries a 16-bit short; split values into low/high halves, capacity first, and reassemble client-side; index map (0..15) is TE's — `NET-005`; `API-012`.
- **Rendering:** baked two-pass `BakedMachineModel` (SOLID base + TRANSLUCENT trim) over `ExtendedBlockState`; fluid-machine running-face recipe R5b (per-type transparent window, +1 texel overlap, flush CUTOUT frame, recessed SOLID fluid, 0.5 UV insets) — `RENDERING.md` §R5/§R5b; `RENDER-012`/`RENDER-021`.
- **World data:** tile/meta preservation; `getMetaFromState` is bijective 0–7 (a constant-0 version collapsed 8 states onto one global id → chunk corruption, fixed) — audit §G.
- **Config overlay icons** ARE the trim art; top default trim is BLUE (`defaultSides[1]=1`) — `SESSION_HANDOFF.md` §6; audit §K.

## Important source locations
- Source tree: `archive\thermal series\`; port tree `archive\thermal series\ThermalExpansion-1.8.9\`.
- Port docs (audit §A): `ARCHITECTURE.md`, `DEPENDENCIES.md`, `FEATURES.md`, `PORTING_LOG.md`, `PORTING_STATUS.md`, `RENDERING.md`, `SESSION_HANDOFF.md`, `ThermalExpansion-1.8.9\FIX_SUMMARY.md`.
- Framework cross-references: `docs\core\SOURCE_AUTHORITY.md` §7, `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`, `docs\subsystems\ENERGY_AND_CAPABILITIES.md`, `docs\subsystems\RENDERING.md`, `docs\subsystems\NETWORKING.md`, `docs\subsystems\GUI_AND_CONTAINERS.md`, `docs\subsystems\MODELS_AND_TEXTURES.md`, `docs\subsystems\TILE_ENTITIES_AND_DATA.md`.
