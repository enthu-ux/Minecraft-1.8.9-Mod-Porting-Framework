# IMPLEMENTATION_NOTES — IC2 Classic (1.7.10 line)

Source of record: `ic2 classic\API_CHANGES.md`, `RENDERING_NOTES.md`, `RENDERING_MIGRATION.md`, `HANDOFF.md`, `KNOWN_ISSUES.md`, `PORTING_LOG.md`, and audit `staging\_audit\ic2-classic.md` §G.1/§I.1/§K/§M/§N.

## Important implementation details
- **Custom network stack:** `FMLIndexedMessageToMessageCodec` on raw Netty; **no** `SimpleNetworkWrapper` (`ARCHITECTURE.md` §Networking). Handlers must be scheduled on the game thread (`KNOWN_ISSUES.md` §M04 polish 5).
- **Deploy ritual:** build → wide two-direction `javap` → record hash → deploy with NO Gradle between verify and copy → verify Prism copy → smoke LAST (`HANDOFF.md` top; `KNOWN_ISSUES.md` §Build hygiene; extraction `BUILD-011`).
- **Server run rule:** `runServer` smoke only twice per milestone (`HANDOFF.md` top).
- **Atlas decision:** sprite-sheet kept byte-identical + sub-icon stitch; single 1.8.9 atlas ("ATLAS DECIDED", `RENDERING_NOTES.md` §1.8.9 port strategy).
- **Machine/render migration (2026-11-30):** TESR→baked for machines/generators/pads/storage/cables, using extended-state **unlisted properties** (option B) via Forge `ISmartBlockModel` + `getExtendedState` (`RENDERING_MIGRATION.md` §Our obstacle). Option A (moving facing/active into the blockstate) rejected as too large (`RENDER-004`).
- **Bake registry key:** the bake is keyed by **blockstate location**, not model location; the installer used `"cable"` instead of `"cableBlock"` and installed nothing (`PORTING_LOG.md` M10 polish 2b; extraction `MODEL-007`).
- **Model-pipeline incidents:** `builtin/entity` routing for TESR-only blocks; wrong modern parent names; stitched-only texture refs replaced by file-backed slice PNGs (`KNOWN_ISSUES.md` §M04 polish 4–7; `MODEL-011`). Parent+elements in one JSON rejected (`KNOWN_ISSUES.md` §M04 batch 9b; `MODEL-001`).

## Target API differences (1.8.9 vs 1.7.10 source)
- `ForgeDirection`→`EnumFacing`; `ChunkCoordinates`→`BlockPos`; `TileEntity.xCoord/yCoord/zCoord`→`getPos()` (`docs\reference\MAPPINGS_AND_API_DISCOVERY.md`; `TE-019`).
- `IIcon`/`ISimpleBlockRenderingHandler` gone → JSON models + TESR/smart model (`RENDER-001`; `docs\subsystems\MODELS_AND_TEXTURES.md`).
- One stitched atlas; `getTextureType()` gone (`RENDERING_NOTES.md` §Source systems; `TARGET_ENVIRONMENT.md` §4.2).
- `OreDictionary.getOreIDs` throws if `stack == null` OR `stack.getItem() == null` (1.7.10 tolerated) — mining-laser NPE fix (`PORTING_LOG.md` 2026-11-29; `KNOWN_ISSUES.md` §M12).
- `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only a negative result means "no tint" — quantum-armour tint fix (`PORTING_LOG.md` 2026-11-30; extraction `ITEM-012`).
- `EnumHelper.addArmorMaterial` 5-arg form; `RenderingRegistry.addNewArmourRendererPrefix` GONE (`API_CHANGES.md` §M12).
- `FloatingTickCount` / jetpack flight via `Platform.resetPlayerInAirTime` (`API_CHANGES.md` §M12).
- Vertex formats: BLOCK = POSITION/COLOR/TEX/LIGHTMAP (no NORMAL); ITEM adds NORMAL + PADDING_1B (`RENDERING_NOTES.md` #1; extraction `RENDER-008`).
- `LayerHeldItem` applies extra 0.375 scale to `renderType==2` items — do not double-apply (`porting ic2c...\PORTING\RENDERING.md` §landmines; `ITEM-015`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs\core\VALIDATION_AND_TESTING.md` — verification taxonomy + build/reobf/deploy ritual (BUILD-001…022).
- `docs\core\TARGET_ENVIRONMENT.md` — 1.8.9 baseline and absent-API list.
- `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`.
- `docs\subsystems\RENDERING.md`, `MODELS_AND_TEXTURES.md`, `NETWORKING.md`, `ENERGY_AND_CAPABILITIES.md`, `TILE_ENTITIES_AND_DATA.md`.
- Extraction records: `BUILD-002`/`BUILD-003`/`BUILD-004`/`BUILD-005`/`BUILD-010`/`BUILD-011`/`BUILD-016`/`BUILD-017`; `MODEL-001`/`MODEL-007`/`MODEL-025`; `RENDER-004`/`RENDER-006`/`RENDER-008`/`RENDER-010`/`RENDER-020`; `ITEM-012`/`ITEM-014`/`ITEM-015`; `COMPAT-007`.

## Port-specific workarounds (labelled as workarounds)
- **(WORKAROUND)** File-backed slice PNGs for item textures that were originally stitched-only sprite names (`KNOWN_ISSUES.md` §M04 polish 7; `MODEL-011`).
- **(WORKAROUND)** Central `RenderCable.preRender/postRender` to manage entity-GL lighting vs BLOCK quads (`KNOWN_ISSUES.md` §M04 polish 3; `RENDER-006`).
- **(WORKAROUND)** Per-face neighbour brightness for opaque TESR cells that store 0 light (`RENDERING_NOTES.md` #3; extraction `RENDER-010`).
- **(WORKAROUND)** `Object[]` + lazy client-only construction to avoid eager `ModelResourceLocation`/`TextureAtlasSprite[]` server-side crashes (this port: `KNOWN_ISSUES.md` §M02; the same pattern is recorded from the 1.10.2 line as `REG-006`).
- **(WORKAROUND)** `getColorFromItemStack` guarded so a zero/negative `getColor()` result means "no tint" (`ITEM-012`; user retest pending).
- **Not a workaround — a rejected approach:** baked-cable prototype `e317d7d` (verdict C, reverted by `c5bc977`); later superseded by the 2026-11-30 migration (`RENDER-020`; `RENDERING_MIGRATION.md`). Root cause of the original in-game break is **not established** (see `KNOWN_ISSUES.md`; `staging\06_UNRESOLVED_QUESTIONS.md` UQ-RENDER-3).
