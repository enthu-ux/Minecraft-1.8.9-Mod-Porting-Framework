# SOURCE_ARCHITECTURE — Extra Utilities

> Mod identity/provenance and mod-specific architecture only (per `docs/core/DOCUMENTATION_STANDARDS.md` §8). Reusable 1.8.9/Forge facts referenced, not restated: `docs/core/*`, `docs/reference/*`, `docs/subsystems/*`. Evidence: `staging/_audit/extrautilities.md` §B/§C/§I/§K/§N; records `MODEL-*`, `RENDER-014/015`, `TE-004/011/015`, `WORLDGEN-017`.

## Original mod architecture
- Package `com.rwtema.extrautils`; entry `ExtraUtilsMod` (`@Mod`) → an **incremental holder** `ExtraUtils` that "grows with each milestone toward the 2034-line source layout"; sided proxies `ExtraUtilsProxy`/`ExtraUtilsClient`; `EventHandlerServer` on the Forge bus — `ARCHITECTURE.md` §Architecture lines 3–15.
- Port shape M1–M15: "isolated scope, no integration shims except the user-ordered embedded RF API" (`ARCHITECTURE.md` lines 53–57; `DEPENDENCIES.md`) — see `DECISIONS.md`.
- Upstream version 1.2.12 (RWTema); the port strips integrations (Baubles/EE3/TCon/Thaumcraft/ThermalFoundation) — `DEPENDENCIES.md` lines 30–31; `staging/_audit/extrautilities.md` §C/§O.

## Important classes and systems
From `staging/_audit/extrautilities.md` §C (citing `ARCHITECTURE.md`/`FEATURES.md`):
- **Blocks/TEs ported (M1–M15):** Magnum Torch; Filing Cabinet (normal + advanced-item, GUI/container); Spikes ×4 + enchanted; Trash Cans ×3 (item/fluid/energy); Angel Block; Chandelier; Bedrockium block + ingot; Redstone Clock/Timer; Sound + Rain Mufflers; Compressed Cobblestone ×16; Peaceful Table; Ender Lily ×8 stages + End worldgen + dungeon loot; Trading Post (+2 packets); Conveyor Belts; Survivalist Generator 1x; Division Sigil; Activation Ritual; Cursed Earth; Unstable Ingot/Nugget/Mobius + 4 tools; Watering Can; Angel Ring + 5 wings; Drum ×2.
- **Client rendering stack:** baked JSON models for static geometry; glint-only TESRs where animation is needed; `SpikeXU2Geometry`/`SpikeBlockModel`/`BakedSpikeModel`/`SpikeModelHandler`; `TileEntitySpikeRenderer`; `DrumGeometry`/`DrumBlockModel`/`DrumItemModel`/`DrumModelHandler`; `LiquidColorRegistry` + `CIELabColorSpace`; angel-ring flap layer — `ARCHITECTURE.md` lines 29–48; `RENDERING.md` §Spikes (M3)/§Drum (M15)/§Angel Ring wings (M14).
- **Network:** minimal `SimpleNetworkWrapper` — `MessageTrade{List,Select}` (M10c) and `MessageAngelWings` (M14) — `ARCHITECTURE.md` lines 22–26; `PORTING_LOG.md` M10c/M14. (Docs contradict "first and only use" vs "second use" — `CONFLICT-065`.)
- **Helpers/registries:** `helper/XUHelper`, `helper/GLHelper`, `network/GuiHandler` (one branch per GUI feature), `RecipeDifficultySpecific`, `RecipeUnsigil`, `RecipeUnstableCrafting` — `ARCHITECTURE.md` lines 35–37; `PORTING_LOG.md` M12/M13.

## Dependencies (required/optional/embedded; licenses)
- **Required:** MC 1.8.9, Forge 11.15.1.2318, JDK 8 — `DEPENDENCIES.md` §Dependencies.
- **Embedded (user-ordered exception):** `cofh.api.energy` 1.8 interfaces + verbatim `IEnergyStorage`/`EnergyStorage` (RF API) — `DEPENDENCIES.md` lines 13–16; `ARCHITECTURE.md` lines 53–54; record `ENERGY-008` context.
- **Not ported / omitted:** ForgeMultipart chandelier/magnum-torch parts (`DEPENDENCIES.md` lines 11–12); Baubles/EE3/TCon/Thaumcraft/ThermalFoundation shims (`DEPENDENCIES.md` lines 30–31; `COMPAT-009`).
- **Multipart library note:** on 1.8.9, `MCMultiPart` replaces `ForgeMultipart` (general framework fact) — `staging/00_DOCUMENTATION_INVENTORY.md` §4.2; not used by the EU scope.
- **License / permission:** **NONE found** in any of the three trees (`LICENSE`/`README`/`COPYING`/`NOTICE`/`CHANGELOG` search) — `staging/_audit/extrautilities.md` §A/§B; flagged as a distribution gap in `docs/core/SOURCE_AUTHORITY.md` §4.

## Mechanics and data flow
- **Rotation:** TE rotation is mirrored into a block-state key via `getActualState` where 1.8.9 baked variants need a key — `PORTING_LOG.md` M11 item 4; `RENDERING.md` §Survivalist Generator (M11).
- **Item models:** registered at the end of preInit via `ModelLoader`; dynamic models installed at `ModelBakeEvent` — `PORTING_LOG.md` M1 item 15, M3b, M15 item 2 (cf. `MODEL-020`).
- **TE→client sync:** `getDescriptionPacket`/`onDataPacket` (reobf `func_145844_m`/`func_145839_a`/`func_145841_b`); `onBlockPlacedBy` calls `markDirty()` + `markBlockForUpdate(pos)` — record `TE-004`; `PORTING_LOG.md` M3l.
- **Comparator:** derived from TE contents; drum = `amount*14/capacity` floor + 1; capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium) — record `TE-015`; `PORTING_LOG.md` M15.
- **Contents persistence:** filing cabinet drops carry `item_no`/`item_i`/`Size` NBT restored on place; drum contents in NBT `tank` (+ `capacity`), stick/sneak-wrench pickup retains contents — record `TE-011`; `PORTING_LOG.md` M2/M15.
- **Worldgen:** Ender Lily mature crops on end stone in the End (+ dungeon chest loot 1-5, 0.03); registry flattened to `enderLily` — record `WORLDGEN-017`; `PORTING_LOG.md` M10b.
- **Network note:** Ender Lily `sendUsePacket` path deliberately dropped ("server runs the same path") — record `NET-006` (classified an unverified assumption).

## Important source locations
- Source (1.7.10 decompiled): `extra utilities 1.7.10 decompiled/` — 527 `.java` + assets + `mcmod.info`; source-line refs used in docs, e.g. magnum torch `ExtraUtils.java:1749-1755`, drum `1757-1762` (`PORTING_LOG.md` M1/M15).
- Secondary reference (XU2): `extra utilities 1.12.2 decompiled/` — used for the spike rendering backport (M3g).
- Port tree: `extrautilities-1.8.9/` — docs `ARCHITECTURE.md`, `DEPENDENCIES.md`, `FEATURES.md`, `PORTING_LOG.md`, `PORTING_STATUS.md`, `RENDERING.md`; `src/` (108 `.java`); `build.gradle`.
