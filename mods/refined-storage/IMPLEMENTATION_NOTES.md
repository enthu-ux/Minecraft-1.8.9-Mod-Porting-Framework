# IMPLEMENTATION_NOTES — Refined Storage (Tree A)

## Important implementation details
- Adaptation rule applied: preserve the source architecture and make the "smallest mechanical change" (audit §I; `ARCHITECTURE.md`).
- Foundation milestone M01 established `block/BlockBase`, `item/ItemBase`, `TileBase`, registries, recipes, models (audit §C).
- Network foundation M02: `api/*` (17 files) + `tile/config/*` + vendored `cofh/api/*` RF (audit §C).
- Energy: mod-local energy + vendored RF 1.8 bridge; RF recorded as core and kept (`PORTING_LOG.md` `## Incompatibility register`; audit §I, `ENERGY-002`, `ENERGY-008`).
- No fluids in the source, so the M10 monitor rework was item-only (audit §K.33).
- Source quirks deliberately preserved (not "fixed"): processor-gated recipes require solderer progression; `crafting_upgrade` `ModelBakery` quirk is source-faithful (audit §F, §N.8; `PORTING_STATUS.md`).

## Target API differences (1.8.9 vs source 1.9.4)
Universal 1.9→1.8.9 facts are owned by `docs/subsystems/*` and `docs/reference/MINECRAFT_1.8.9.md`; only the RS-specific applications are recorded here. Citing audit §K:
- Flat items need an explicit `display` block; 1.8.9 `builtin/generated` does not carry 1.9's implicit hand transforms. Applied to `models/item/silicon.json` and `models/item/quartz_enriched_iron.json`; rule recorded in `RENDERING.md` (audit §G, §K.1; `MODEL-018`). Reference: `docs/subsystems/MODELS_AND_TEXTURES.md`.
- 1.8.9 `BuiltInModelLoader`/`GameData` block→item map is populated only by block registration: missing `registerBlock(RefinedStorageBlocks.CABLE)` caused NPE at `ModelLoader.setCustomModelResourceLocation` (audit §G, §K.13). Reference: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`.
- Registration differs 1.8.9 vs 1.9+ (`registerBlock`/`registerItem` with mod-id prefixing keeps names stable) (audit §K.14). Reference: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`.
- `InventoryHelper.spawnItemStack` → `Block.spawnAsEntity`; `BlockPistonBase.getFacingFromEntity` / `SPacketUpdateTileEntity` names are 1.9-only and need per-feature remapping (audit §K.19; `## Incompatibility register` item 7). Reference: `docs/reference/MINECRAFT_1.8.9.md`.
- JEI 2.28 (1.8.9) API shape vs 3.x/4.x: `IRecipeHandler.getRecipeCategoryUid(recipe)` overload is 3.x-only; `addRecipeCategoryCraftingItem` has no 2.28 equivalent; 3 empty deprecated lifecycle overrides required (audit §K.27; `PORTING_LOG.md` `## M07`; `COMPAT-004`). Reference: `docs/subsystems/COMPATIBILITY.md`.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Verification labels and build/deploy ritual: `docs/core/VALIDATION_AND_TESTING.md`.
- Source vs target authority, provenance, conflicts policy: `docs/core/SOURCE_AUTHORITY.md`.
- Rendering / flat-item `display` / baked-vs-TESR: `docs/subsystems/RENDERING.md`, `docs/subsystems/MODELS_AND_TEXTURES.md`.
- Registration, `@ObjectHolder`, side safety: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`, `docs/subsystems/CLIENT_SERVER_SEPARATION.md`.
- Networking / sync: `docs/subsystems/NETWORKING.md`, `docs/subsystems/TILE_ENTITIES_AND_DATA.md`.
- Energy / capabilities / RF bridge: `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
- GUI/containers: `docs/subsystems/GUI_AND_CONTAINERS.md`.
- Mod integration (JEI / Storage Drawers): `docs/subsystems/COMPATIBILITY.md`.
- Common migration traps: `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md`.
- Vanilla/Forge 1.8.9 API facts: `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.

## Port-specific workarounds (labelled as workarounds)
- **Workaround:** RedstoneFlux API 1.8 vendored into the tree (`cofh.api.energy`) as the energy bridge because Forge Energy does not exist in 1.8.9; LGPLv3 attribution preserved (`ENERGY-008`; `DEPENDENCIES.md`). Reference: `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
- **Workaround / soft-dependency:** JEI is a provided-scope compile dependency; JEI search sync needs JEI installed and "falls back cleanly" without it (`COMPAT-004`; `PORTING_STATUS.md`).
- **Workaround:** Storage Drawers compat via the vendored `com.jaquadro` API tree (`M09`; `COMPAT-002`). Whether this is active or was re-dropped is contradicted in the docs — see `KNOWN_ISSUES.md`.
- Multi-source `Copy-Item` to a non-existent `textures/gui/` silently misplaced PNGs (M05); fixed by creating the directory and copying individually (audit §G, §M.4). This is an environment/tooling hazard, not a code workaround.
