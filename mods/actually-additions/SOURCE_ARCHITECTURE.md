# SOURCE_ARCHITECTURE — Actually Additions

## Original mod architecture
- Upstream: Actually Additions **1.11.2 (r110)** — the behavioural authority. Fork base: `ActuallyAdditions-1.8.9` **r26**. Evidence: audit §B; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §1; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.7.
- `PORTING/ARCHITECTURE.md` → `## Layers` lists the target structure "to be reproduced on 1.8.9": api, mod, blocks, items, tile, inventory, network, booklet, gen, event, config, jei, util. The audit notes these describe **target structure, not a statement of implementation** (audit §C).

## Important classes and systems
- `ActuallyAdditions` (mod class), `BlockBase`, `TileEntityBase`, `Util`, `PacketHandler`, `InitBlocks` — present in the reobf `javap` samples. Evidence: audit §A (`evidence/reobf-javap-sample.txt`, `reobf-javap-last.txt`).
- `BlockBase` uses `PropertyInteger meta` with `getStateFromMeta`/`getMetaFromState`; r26 registry names are camelCase (`block_coal_generator` is the 1.11.2 snake_case form). Evidence: audit §K; `staging/03` §A.1; `staging/04` §1.
- `ModUtil.MOD_ID` is capitalised `"ActuallyAdditions"`; language keys use lowercase (`MOD_ID_LOWER`). Evidence: audit §K; record `API-004`.
- Energy: `CustomEnergyStorage` over the vendored CoFH RF `IEnergyStorage`, re-applying saved energy after level restoration. Evidence: `ENERGY-002`, `ENERGY-006`; `ARCHITECTURE.md` item 2.
- Laser relay beam: per-endpoint TESR removed → `RenderWorldLastEvent` handler (`mod/event/RenderLaserEvent`, `AssetUtil#renderLaser`). Evidence: `RENDER-016`, `TE-003`; `PORTING_LOG.md` §SLICE 2b.
- Storage crate (`blockGiantChest`) model/texture and laser-relay model/texture are AA-specific rendering work (slices r30/r31). Evidence: audit §C, §G, §M.

## Dependencies (required/optional/embedded; licenses)
- Embedded/vendored: CoFH RF API under `src/main/java/cofh/api/energy` (already vendored in r26); InvTweaks API vendored (r26, "no runtime dep"); OpenBlocks XP credit. Evidence: `DEPENDENCIES.md`; `staging/04` §1.
- Forge Energy is absent on 1.8.9 → CoFH RF substituted (`ENERGY-002`).
- Dropped: Tesla (`net.darkhax.tesla`) and `CommonCapabilities` ("NO EQUIV"). Evidence: `COMPAT-005`; `API_DELTA.md` §5; `DEPENDENCIES.md`.
- Soft/optional: JEI (`deobfCompile`; plugin class referenced only from a compat class); ExtraUtils2/JEI guarded integration stubs (`isModLoaded` + reflection/no-op). Evidence: `COMPAT-004`, `COMPAT-006`; `DEPENDENCIES.md`.
- Licenses: `LICENSE.md` is present in both trees but classified as license/noise in the audit (not analysed — audit §A). Embedded RF licence treated as LGPLv3 with attribution retained in the framework record (`ENERGY-008`, RS-A). AA's own upstream permission basis is `NOT STATED` in the audited docs.

## Mechanics and data flow
- Registration/lifecycle: register during preInit via `GameRegistry` + `setRegistryName`; no `RegistryEvent` (`REG-011`, `REG-015`). Models bound at end of preInit (`API-003`).
- Energy: CoFH RF storage; level/capacity restored **before** stored energy to avoid clamp-on-load loss (`ENERGY-006`).
- TE sync: `getDescriptionPacket` → `S35PacketUpdateTileEntity` (1.8.9 has no `getUpdateTag`/`handleUpdateTag`) — `ARCHITECTURE.md` item 3; `TE-004` / `NET-009`.
- Networking: port generic `PacketServerToClient` / `PacketClientToServer` + `IDataHandler` 1:1; delete per-purpose packets — `ARCHITECTURE.md` item 4; `NET-001` / `NET-002`.
- Laser beam: per-frame `RenderWorldLastEvent` walking relays; requires both endpoints loaded, skips pairs whose midpoint is beyond 64 blocks, draws with `AssetUtil#renderLaser` (0.35 alpha, 0.05 half-width, red, 120-tick spin) — `TE-003`.
- Worldgen (not started): lush caves (cascading) + black quartz ore; M7 targets worm / lush caves / villages; upstream r110 is the authority for the "cascading world gen" fix — `WORLDGEN-018`; `UQ-WORLDGEN-7`.
- Text/items: `IChatComponent` / `ChatComponentText` / `EnumChatFormatting` / `StatCollector`; no `EnumHand`, no `ItemStack.EMPTY`, use `StackUtil.isStackEmpty` — `ARCHITECTURE.md` items 5–6; `API-002` / `API-016`.

## Important source locations
- Upstream: `actually additions\ActuallyAdditions-1.11.2\` (incl. `update\changelog.md`), `ActuallyAdditions-1.11.2\README.md`.
- Fork base: `actually additions\ActuallyAdditions-1.8.9\` (r26 changelog).
- Port docs/evidence: `actually additions\PORTING\` (`ARCHITECTURE.md`, `API_DELTA.md`, `DEPENDENCIES.md`, `ASSUMPTIONS.md`, `FEATURE_LEDGER.md`, `FEATURES.md`, `PORT_PLAN.md`, `RENDERING.md`, `TEST_MATRIX.md`, `PORTING_LOG.md`, `STATE.md`, `SLICE.md`, `evidence\`).

Framework references: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`, `ENERGY_AND_CAPABILITIES.md`, `NETWORKING.md`, `RENDERING.md`, `MODELS_AND_TEXTURES.md`, `TILE_ENTITIES_AND_DATA.md`, `WORLDGEN.md`; `docs/reference/FORGE_1.8.9.md`, `docs/reference/MINECRAFT_1.8.9.md`.
