# SOURCE_ARCHITECTURE — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Audit: `staging\_audit\thermal-expansion.md`. Distinct from `mods\thermal-series\` (1.7.10 upstream).

## Original mod architecture
- Upstream 1.5.2 source: Thermal Expansion 2.4.6.0 + CoFH Core 1.5.2.5 on MC 1.5.2 / Forge 7.8.1.738 era; old `cpw.mods.fml` API + `@NetworkMod` — `ASSUMPTIONS.md` §table; audit §B.
- **One jar, two mod containers** (`CoFHCore` + `ThermalExpansion`) — `ARCHITECTURE.md` §"One jar, two mod containers"; `ASSUMPTIONS.md` §Other assumptions #1.
- Source registry model: numeric block id + 4-bit metadata.
- Source rendering: `IIcon` / `registerIcons` / `RenderBlocks` / `ISimpleBlockRenderingHandler` (ISBRH); block items drawn via ISBRH `renderInventoryBlock` (per-type sprite + core); plain items via `IItemRenderer.renderItem` — audit §K.
- Source energy: CoFH / BuildCraft MJ power (`buildcraft.api.power`), `PowerProviderAdv` / `PowerProviderTesseract`.
- Source fluids: `net.minecraftforge.liquids` (`LiquidStack` / `LiquidTank` / `ITankContainer`).
- Source networking: `@NetworkMod` / `Packet250CustomPayload`.

## Important classes and systems
- Mod entry `cofh.thermalexpansion.ThermalExpansion`; CoFH Core minimum (config, localization, utils, packet framework, GUI framework, icon/render registry) — `STATE.md` §"What slice 1 delivers".
- TE base block/tile roots, inventory, redstone control, creative tab, machine block + Pulverizer — `STATE.md` §"What slice 1 delivers".
- Machine rendering: `thermalexpansion.render.MachineModel` (baked; later slices) vs `RenderMachine` TESR (deleted `CF1-3`) — `RENDERING.md` §Machine block; audit §P3.
- Energy: `PowerProviderAdv.configure(0, 2, …)` verbatim; `PowerProviderTesseract`; `LiquidTankAdv` over `IFluidTank` — `API_DELTA.md` §Energy/§Fluids; `S5-D8`; `S3-D1`.
- Devices/systems delivered across slices: Energy Cell (slice 2); Steam + Magmatic Engines (slice 3); Redstone Energy Conduit type 0 + Crescent Hammer (slice 4); Tesseracts energy/liquid/item (slice 5); Magma Crucible + Liquid Transposer + TE liquids + fluid blocks/buckets + Hardened Glass (slice 6) — `STATE.md` §"What slice N delivers"; audit §C.

## Dependencies (required/optional/embedded; licenses)
- **Embedded / required:** CoFH Core (same jar) — `ARCHITECTURE.md`.
- **Embedded:** shaded BuildCraft API subset shipped under the real `buildcraft.api` namespace for MJ interface identity. `S2-D7` restored it after `S1-D1` had used a local namespace; `S1-D1`'s "classpath collision" reason was later called "unfounded" (contradiction retained, not resolved) — `ARCHITECTURE.md` §Energy; `API_DELTA.md` §Energy; `staging\07` CONFLICT-118; `ENERGY-009`.
- The shipped BuildCraft API subset has **no `IPipeTile`**, so the 1.5.2 `IPipeTile` exclusion cannot be checked (`S4-D4`) — `PORTING_LOG.md`.
- **Optional plugins (documented NOT STARTED):** CC, Forestry, IC2, Metallurgy, MFR, NEI; BuildCraft plugin (pipes/triggers) — `PORTING_STATUS.md` §Not started.
- **Licenses:** no LICENSE file in the source tree; `ASSUMPTIONS.md` §LEGAL GATE records the situation as "INFERRED / needs user confirmation if distribution is ever intended." Distribution-blocking provenance gap — audit §H/§O; `docs\core\SOURCE_AUTHORITY.md` §4.

## Mechanics and data flow
- Energy semantics: `PowerProviderAdv.configure(0, 2, …)` preserved verbatim; `PowerProviderTesseract` static initialiser "inverts `energyRequest` twice … preserved verbatim" (`S5-D8`) — audit §H/§K.
- Fluids: `net.minecraftforge.liquids` → Forge fluid API; `ITankContainer.fill(int,..)` overloads dropped, `canFill`/`canDrain` added; `LiquidTankAdv` over `IFluidTank` — `ARCHITECTURE.md` §Fluids; `S3-D1`/`S6-D5`.
- GUI energy/fluid sync: vanilla `ICrafting.sendProgressBarUpdate` 16-bit channel reused; large RF/tank values split capacity-first into low/high halves — `S6-D3`; `NET-005`; `docs\subsystems\NETWORKING.md`, `docs\subsystems\GUI_AND_CONTAINERS.md`.
- Networking: `SimpleNetworkWrapper` on channel "CoFH"; CoFH packet id space preserved; main-thread scheduling — `ARCHITECTURE.md` §Networking; `S1-D3`; `NET-001`/`NET-002`.
- Rendering data flow: baked model + TESR replaces ISBRH; two-pass baked `MachineModel` over `ExtendedBlockState`; the energy-cell/tesseract frame is a 12-quad hollow shell (outer + 6 inner plates) with core UVs copied verbatim from `CCModel.generateBlock` — `RENDERING.md` §Machine block/§Energy cell/§Tesseracts; audit §K.

## Important source locations
- Source (upstream): `../../thermal+cofh decompiled 1.5.2` (381 `.java`) — `ASSUMPTIONS.md` §table.
- Port tree docs: `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\` (see audit §A document inventory).
- Evidence: `thermal expansion classic\...\evidence\*.txt` (slice1–6 summaries/commands; `mj_compat_smoke_*.txt`).
- Framework cross-references: `docs\core\SOURCE_AUTHORITY.md` (rank-1 behaviour / rank-2 implementation), `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`, `docs\subsystems\ENERGY_AND_CAPABILITIES.md`, `docs\subsystems\RENDERING.md`, `docs\subsystems\MODELS_AND_TEXTURES.md`, `docs\subsystems\NETWORKING.md`, `docs\subsystems\GUI_AND_CONTAINERS.md`, `docs\subsystems\ITEMS_AND_INVENTORY.md`.
