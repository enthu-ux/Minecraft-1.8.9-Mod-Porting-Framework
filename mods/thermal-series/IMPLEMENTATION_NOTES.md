# IMPLEMENTATION_NOTES — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Audit `staging\_audit\thermal-expansion.md`; records cited by ID from `staging\extractions\`.

## Important implementation details
- Binding decisions D1..D13 govern the port (see `DECISIONS.md`) — `PORTING_STATUS.md` §15; `SESSION_HANDOFF.md` §7.
- Energy: per `PORTING_STATUS.md` §6, an own `EnergyStorageAdv` subclass decouples from the version-unstable cofh base; per `FIX_SUMMARY.md`, a reflection fallback in `TileMachineBase.applyClientEnergy()`. Both are recorded for the same `EnergyStorage.setCapacity` symptom — **not resolved** (`staging\07` CONFLICT-126; `ENERGY-005` vs `ENERGY-010`).
- GUI energy/fluid sync: `ICrafting.sendProgressBarUpdate` is 16-bit; split into capacity-first lo/hi halves. "Full live map is now 16 bars" (`SESSION_HANDOFF.md` §6) vs "bars 20–25" (`PORTING_STATUS.md` §3/§13) — **not resolved** (`staging\07` CONFLICT-122; `NET-005`).
- Energy NBT load-clamp: restore capacity/level before stored energy (up-tier data loss) — `PORTING_STATUS.md` §6; `ENERGY-006`.
- Rendering: `render/BakedMachineModel` baked two-pass machine (ISmartBlockModel over `ExtendedBlockState` sideCache; FaceBakery trim quads in the chunk mesh) — `RENDERING.md` §R5; `RENDER-021`. Fluid-machine running-face R5b recipe (per-type transparent window, +1 texel overlap, flush CUTOUT frame, recessed SOLID fluid, 0.5 UV insets, transparent-RGB-flooded art), user-verified 2026-09-22 — `RENDERING.md` §R5b; `RENDER-012`.
- Registry names lowercase (D5); one minimal `SimpleNetworkWrapper` channel `TEPackets` (client→server) plus vanilla description NBT + container bars (server→client) (D4) — `PORTING_STATUS.md` §15.
- Accumulator rain: Forge `getTopSolidOrLiquidBlock`/`canSeeSky` returned incorrect results → replaced with a direct column scan — `PORTING_STATUS.md` §6.
- Register a `RecipeSorter` priority for every custom `IRecipe` class (FML `RecipeSorter.getPriority()` hang) — `SESSION_HANDOFF.md` §6.
- `getMetaFromState` is bijective 0–7 (a constant-0 version collapsed 8 states onto one global id → chunk corruption) — `PORTING_LOG.md` "2026-09-08 — Session 3"; audit §G.

## Target API differences (1.8.9 vs source 1.7.10)
- Mappings (`citations in staging\03` §B.3): `ForgeDirection` → `EnumFacing`; `ISidedInventory(int)` → `EnumFacing`; `SlotFurnace` → `SlotFurnaceOutput`; `IIcon`/`RenderBlocks`/ISBRH → JSON models + state mappers/TESRs; `Tessellator.instance` → `Tessellator.getInstance().getWorldRenderer()`; `cpw.mods.fml.*` → `net.minecraftforge.fml.*`.
- Forge Energy (`net.minecraftforge.energy.*`/`CapabilityEnergy`) absent → embed the RF 1.8 API — `ENERGY-002`; `ENERGY-008`.
- GUI sync: `1.7.10`-era `sendProgressBarUpdate` capacity/energy split; 16-bit truncation — `NET-005`; `API-012`.
- `Item.doesContainerItemLeaveCraftingGrid` does not exist in 1.8.9 (added 1.9) → `getRemainingItems` — `DEPENDENCIES.md` §2.
- `ItemStack.stackTagCompound` is private → use accessors — `ARCHITECTURE.md` §13.1; `API-011`.
- `ModelLoader.setCustomModelResourceLocation` in `init()` is too late → end of preInit — `SESSION_HANDOFF.md` §6; `MODEL-020`.
- 1.8.9 blocks atlas auto-prepends `textures/blocks/` (items: `textures/items/`); 1.8.9 JSONs use literal `thermalexpansion:blocks/...` paths with the SAME files — `DEPENDENCIES.md` §2; `RENDERING.md` §R5.
- Forge 1.8.9 `ModelBlock.Deserializer` rejects a model declaring both `parent` and `elements` (B-FRAME) — `MODEL-001`; audit §G.
- `RenderItem` overwrites baked vertex colours; cell item tint uses `getColorFromItemStack` — `ITEM-011`; audit §G.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Rules: `docs\core\PORTING_PRINCIPLES.md` (R-I1/R-I2/R-F2), `docs\core\TARGET_ENVIRONMENT.md` §4.2, `docs\core\VALIDATION_AND_TESTING.md` §2/§3, `docs\core\SOURCE_AUTHORITY.md` §7.
- Reference: `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`.
- Subsystems: `docs\subsystems\ENERGY_AND_CAPABILITIES.md` (`ENERGY-005`/`ENERGY-006`/`ENERGY-010`), `docs\subsystems\RENDERING.md` (`RENDER-012`/`RENDER-021`/`ITEM-011`), `docs\subsystems\NETWORKING.md` (`NET-005`/`API-012`), `docs\subsystems\GUI_AND_CONTAINERS.md` (`NET-005`/`GUI-005`), `docs\subsystems\MODELS_AND_TEXTURES.md` (`MODEL-001`/`MODEL-012`/`MODEL-013`), `docs\subsystems\TILE_ENTITIES_AND_DATA.md` (`ENERGY-006`).
- Extraction records cited above: `ENERGY-005`, `ENERGY-006`, `ENERGY-010`, `NET-005`, `RENDER-012`, `RENDER-021`, `MODEL-001`, `MODEL-012`, `MODEL-013`, `MODEL-020`, `ITEM-011`, `API-011`, `API-012`, `REG-015`.

## Port-specific workarounds (labelled as workarounds)
- **WORKAROUND:** reflection fallback that uses `getDeclaredField()` + `setAccessible(true)` (the original `getField()` silently failed on protected `EnergyStorage.capacity`/`energy`) — `ENERGY-005`; explicitly labelled a workaround; contradicted by the `EnergyStorageAdv` account (`ENERGY-010`) — not resolved.
- **Guard (design):** energy NBT restored capacity-first to avoid clamp-on-load loss — `ENERGY-006`.
- **Workaround:** direct column scan for Accumulator rain because Forge `getTopSolidOrLiquidBlock`/`canSeeSky` returned incorrect results — `PORTING_STATUS.md` §6.
- **User-verified binding recipe:** fluid-machine running-face recipe R5b — `RENDERING.md` §R5b; `RENDER-012`.
- **Deferred:** CCL/CCModel path "slated for removal" but not yet implemented — `DEPENDENCIES.md` §1.7.
